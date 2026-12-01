import { registerDestructor } from "@ember/destroyable"
import { capabilities, setModifierManager } from "@ember/modifier"
import { trackedObject } from "@ember/reactive/collections"
import { createCache, getValue } from "@glimmer/tracking/primitives/cache"
import type { ModifierLike } from "@glint/template"
import type {
  OptionsOf,
  Part,
  Primitive,
  PropsOf,
  SlotName,
  StateOf,
  TypesOf,
} from "@ui-sdk/core"
import {
  applyAttrs,
  attrs as partAttrs,
  bind,
  conditional,
  keep,
  present as isPresent,
  partState,
  releaseAttrs,
  renderVersion,
  selectedKeys,
  subscribe,
  unwatched,
} from "@ui-sdk/core/renderer"

let ids = 0

/**
 * The instance of a primitive that a root component holds, and that its
 * parts read. Made by `usePrimitive`.
 */
class PrimitiveHandle<P extends Primitive> {
  readonly #primitive: P
  readonly #latest: ReturnType<typeof createCache<ReturnType<P>>>
  #instance: ReturnType<P> | undefined
  #unsubscribe: (() => void) | undefined
  readonly #bound = new Set<{ refresh: () => void }>()
  readonly #rendered = trackedObject({ version: -1 })
  #version = -1
  #queued = false
  #refreshing = false

  constructor(primitive: P, options: () => OptionsOf<P>) {
    const id = nextId()
    this.#primitive = primitive
    this.#latest = createCache(() => {
      const latest = Object.assign({}, options(), { id })
      if (!this.#instance) {
        this.#instance = this.#make(latest)
      } else {
        this.#instance.setOptions(latest)
      }
      return this.#instance
    })
  }

  /** The core instance, with its options from the latest args. */
  get instance() {
    return getValue(this.#latest)!
  }

  /** The methods its definition declares, like Tabs' `setValue`. */
  get api() {
    return this.instance.api as TypesOf<P>["api"]
  }

  /** Reads the instance's render version, so a change renders the reader again. */
  track() {
    void this.#rendered.version
  }

  destroy() {
    this.#unsubscribe?.()
    this.#unsubscribe = undefined
    this.#instance?.destroy()
  }

  // A part's attributes can name another part's element, like a tab's
  // `aria-controls`, so the parts bound in one render update them all once.
  bound(binding: { refresh: () => void }, isBound: boolean) {
    if (isBound) {
      this.#bound.add(binding)
    } else {
      this.#bound.delete(binding)
    }
    if (this.#refreshing) {
      return
    }
    this.#refreshing = true
    queueMicrotask(() => {
      this.#refreshing = false
      for (const other of this.#bound) {
        other.refresh()
      }
    })
  }

  #make(latest: OptionsOf<P> & { id: string }) {
    const instance = unwatched(() => this.#primitive(latest)) as ReturnType<P>
    if (instance.preview(latest)) {
      instance.setOptions(latest)
    }
    keep(instance)
    this.#unsubscribe = instance.subscribe(() => this.#hear())
    return instance
  }

  // Core reports changes while Ember renders too, like the options an arg
  // sets or a panel measured as it binds, and Ember can't take a tracked
  // write then. One write per change, after the code that changed it.
  #hear() {
    if (this.#queued) {
      return
    }
    this.#queued = true
    queueMicrotask(() => {
      this.#queued = false
      this.#rerender()
    })
  }

  #rerender() {
    const instance = this.#instance
    if (!instance || !this.#unsubscribe) {
      return
    }
    const version = renderVersion(instance)
    if (version !== this.#version) {
      this.#version = version
      this.#rendered.version = version
    }
  }
}

/**
 * One part of a primitive for a component: its state and presence for the
 * template, and the element `{{part}}` binds it to.
 */
class PartBinding<P extends Primitive, S extends SlotName<P>> {
  readonly #handle: PrimitiveHandle<P>
  readonly #slot: S
  readonly #props: () => PropsOf<P, S>
  readonly #channel = `ember:${ids++}`
  #subscribed: { part: Part; keys: unknown; stop: () => void } | undefined
  #element: HTMLElement | undefined
  #bound: { part: Part; unbind: () => void } | undefined

  constructor(
    owner: object,
    handle: PrimitiveHandle<P>,
    slot: S,
    props: () => PropsOf<P, S>
  ) {
    this.#handle = handle
    this.#slot = slot
    this.#props = props
    registerDestructor(owner, () => {
      this.detach()
      this.#subscribed?.stop()
      this.#subscribed = undefined
    })
    // Made in render order, so parts that follow, like the selected tab's
    // panel, know the parts before them from the first render.
    this.#part()
  }

  /** Whether the part's element should be in the page. */
  get isPresent() {
    return isPresent(this.#listen())
  }

  /** The part's state, like whether a tab is selected. */
  get state() {
    return partState(this.#listen()) as StateOf<P, S>
  }

  attach(element: HTMLElement) {
    this.#element = element
    this.update()
  }

  update() {
    const element = this.#element
    if (!element) {
      return
    }
    const part = this.#part()
    applyAttrs(element, partAttrs(part), this.#channel)
    if (this.#bound?.part === part) {
      return
    }
    this.#bound?.unbind()
    this.#bound = { part, unbind: bind(part, element) }
    this.#handle.bound(this, true)
  }

  detach() {
    if (!this.#bound) {
      return
    }
    this.#bound.unbind()
    this.#bound = undefined
    releaseAttrs(this.#element!, this.#channel)
    this.#element = undefined
    this.#handle.bound(this, false)
  }

  refresh() {
    if (this.#element && this.#bound) {
      applyAttrs(this.#element, partAttrs(this.#bound.part), this.#channel)
    }
  }

  #listen() {
    const part = this.#part()
    this.#handle.track()
    return part
  }

  #part() {
    const part = this.#handle.instance.part(this.#slot, this.#props())
    const keys = selectedKeys(part)
    const current = this.#subscribed
    if (current?.part !== part || current.keys !== keys) {
      current?.stop()
      this.#subscribed = {
        part,
        keys,
        stop: subscribe(part, (liveOnly) => this.#hear(part, liveOnly)),
      }
    }
    return part
  }

  #hear(part: Part, liveOnly: boolean) {
    if (liveOnly && !conditional(part)) {
      return
    }
    if (this.#bound?.part === part) {
      this.refresh()
    }
  }
}

/**
 * An id for a part that needs its own, like one of several popover triggers.
 */
function nextId() {
  return `ui-sdk-${ids++}`
}

/**
 * A component's args as a primitive's options or a part's props, read one by
 * one so each is tracked, without the `omit` keys.
 */
function argsOf<Args extends object, Omitted extends keyof Args = never>(
  args: Args,
  ...omit: Omitted[]
) {
  const options = {} as Omit<Args, Omitted>
  for (const key of Object.keys(args) as (keyof Args)[]) {
    if (!omit.includes(key as Omitted)) {
      ;(options as Args)[key] = args[key]
    }
  }
  return options
}

/**
 * A key for `<Provide>` and `<Consume>` from `ember-primitives/dom-context`,
 * like the one a root provides its handle under. Its return type tells
 * `<Consume>` the type of what it finds.
 */
function contextKey<T>(name: string) {
  const key: () => T = () => {
    throw new Error(`${name} is a context key, not a function`)
  }
  return key
}

/**
 * Creates an instance of a primitive for a root component, keeps its options
 * in step with what `options` reads, and destroys it with `owner`.
 */
function usePrimitive<P extends Primitive>(
  owner: object,
  primitive: P,
  options: () => OptionsOf<P>
) {
  const handle = new PrimitiveHandle(primitive, options)
  registerDestructor(owner, () => handle.destroy())
  return handle
}

/**
 * One part of `handle` for a component, which lasts as long as `owner`.
 * Put it on an element with `{{part}}`.
 */
function usePart<P extends Primitive, S extends SlotName<P>>(
  owner: object,
  handle: PrimitiveHandle<P>,
  slot: S,
  props = () => ({}) as PropsOf<P, S>
) {
  return new PartBinding(owner, handle, slot, props)
}

/**
 * One part for a component that finds its handle in the page with
 * `<Consume>`. The template calls `of` with that handle.
 */
function usePartOf<P extends Primitive, S extends SlotName<P>>(
  owner: object,
  slot: S,
  props = () => ({}) as PropsOf<P, S>
) {
  let binding: PartBinding<P, S> | undefined
  return {
    of: (handle: PrimitiveHandle<P>) =>
      (binding ??= new PartBinding(owner, handle, slot, props)),
  }
}

/** The args every part and root with an element takes beside its props. */
type RenderArgs = {
  /**
   * The tag to render instead of the default one, like `"a"` for a link.
   */
  render?: keyof HTMLElementTagNameMap
}

type PartModifierSignature = {
  Element: HTMLElement
  Args: { Positional: [binding: PartBinding<any, any>] }
}

type ModifierArgs = { positional: [PartBinding<any, any>] }
type ModifierState = { element?: HTMLElement; binding?: PartBinding<any, any> }

/**
 * Binds an element to a part from `usePart`: its attributes, its listeners
 * and its behavior, like focus and positioning.
 */
const part = setModifierManager(
  () => ({
    capabilities: capabilities("3.22"),
    createModifier: () => ({}) as ModifierState,
    installModifier(
      state: ModifierState,
      element: Element,
      args: ModifierArgs
    ) {
      state.element = element as HTMLElement
      state.binding = args.positional[0]
      state.binding.attach(state.element)
    },
    updateModifier(state: ModifierState, args: ModifierArgs) {
      const binding = args.positional[0]
      if (state.binding === binding) {
        binding.update()
        return
      }
      state.binding?.detach()
      state.binding = binding
      binding.attach(state.element!)
    },
    destroyModifier(state: ModifierState) {
      state.binding?.detach()
    },
  }),
  {}
) as unknown as ModifierLike<PartModifierSignature>

export {
  argsOf,
  contextKey,
  nextId,
  part,
  PartBinding,
  PrimitiveHandle,
  usePart,
  usePartOf,
  usePrimitive,
}
export type { RenderArgs }
