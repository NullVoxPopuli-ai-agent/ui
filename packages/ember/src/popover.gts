import Component from "@glimmer/component"
import type { TOC } from "@ember/component/template-only"
import {
  popover,
  type PopoverContentProps,
  type PopoverOptions,
  type PopoverPrimitive,
  type PopoverTriggerProps,
} from "@ui-sdk/core/popover"
import { portalTarget } from "@ui-sdk/core/renderer"
import { Consume, Provide } from "ember-primitives/dom-context"
import {
  argsOf,
  contextKey,
  nextId,
  part,
  usePartOf,
  usePrimitive,
  type PartBinding,
  type PrimitiveHandle,
  type RenderArgs,
} from "./use-primitive.ts"

type Handle = PrimitiveHandle<PopoverPrimitive>
type Container = Element | DocumentFragment | null | undefined

const PopoverContext = contextKey<Handle>("PopoverContext")
const PopoverContainer = contextKey<{ container: Container }>(
  "PopoverContainer"
)

/**
 * The button that opens the popover.
 * @experimental
 */
class PopoverTrigger extends Component<{
  Element: HTMLElement
  Args: Omit<PopoverTriggerProps, "controller"> & RenderArgs
  Blocks: { default: [] }
}> {
  trigger = usePartOf<PopoverPrimitive, "trigger">(this, "trigger", () =>
    Object.assign(argsOf(this.args, "render"), { id: this.id })
  )
  id = nextId()

  get tag() {
    return this.args.render ?? "button"
  }

  get type() {
    return this.tag === "button" ? "button" : undefined
  }

  <template>
    <Consume @key={{PopoverContext}} as |context|>
      {{#let
        (this.trigger.of context.data) (element this.tag)
        as |trigger Tag|
      }}
        {{#if trigger.isPresent}}
          <Tag type={{this.type}} {{part trigger}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * The content's own element. It provides the popover again inside it, so
 * the parts in content rendered into a container still find it.
 */
const ContentElement = <template>
  {{#let (element @tag) as |Tag|}}
    <Tag {{part @binding}} ...attributes>
      <Provide @data={{@handle}} @key={{PopoverContext}} @element={{false}}>
        {{yield}}
      </Provide>
    </Tag>
  {{/let}}
</template> satisfies TOC<{
  Element: HTMLElement
  Args: {
    binding: PartBinding<PopoverPrimitive, "content">
    handle: Handle
    tag: keyof HTMLElementTagNameMap
  }
  Blocks: { default: [] }
}>

/**
 * The panel itself, positioned against its trigger, named by its title and
 * described by its description. It's in the page while it's shown.
 * @experimental
 */
class PopoverContent extends Component<{
  Element: HTMLElement
  Args: PopoverContentProps &
    RenderArgs & {
      /** Renders the popup into this element instead of in place. */
      container?: Container
    }
  Blocks: { default: [] }
}> {
  content = usePartOf<PopoverPrimitive, "content">(this, "content", () =>
    argsOf(this.args, "render", "container")
  )

  get tag() {
    return this.args.render ?? "div"
  }

  // Ember renders into an element or a shadow root.
  targetFor = (fromRoot: Container) =>
    this.args.inline
      ? null
      : (portalTarget(this.args.container ?? fromRoot) as
          | Element
          | ShadowRoot
          | null)

  <template>
    <Consume @key={{PopoverContext}} as |context|>
      <Consume @key={{PopoverContainer}} as |root|>
        {{#let
          (this.content.of context.data) (this.targetFor root.data.container)
          as |content target|
        }}
          {{#if content.isPresent}}
            {{#if target}}
              {{#in-element target insertBefore=null}}
                <ContentElement
                  @binding={{content}}
                  @handle={{context.data}}
                  @tag={{this.tag}}
                  ...attributes
                >
                  {{yield}}
                </ContentElement>
              {{/in-element}}
            {{else}}
              <ContentElement
                @binding={{content}}
                @handle={{context.data}}
                @tag={{this.tag}}
                ...attributes
              >
                {{yield}}
              </ContentElement>
            {{/if}}
          {{/if}}
        {{/let}}
      </Consume>
    </Consume>
  </template>
}

/**
 * The popover's title, which names it.
 * @experimental
 */
class PopoverTitle extends Component<{
  Element: HTMLElement
  Args: RenderArgs
  Blocks: { default: [] }
}> {
  title = usePartOf<PopoverPrimitive, "title">(this, "title")

  get tag() {
    return this.args.render ?? "h2"
  }

  <template>
    <Consume @key={{PopoverContext}} as |context|>
      {{#let (this.title.of context.data) (element this.tag) as |title Tag|}}
        {{#if title.isPresent}}
          <Tag {{part title}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * Text that describes the popover.
 * @experimental
 */
class PopoverDescription extends Component<{
  Element: HTMLElement
  Args: RenderArgs
  Blocks: { default: [] }
}> {
  description = usePartOf<PopoverPrimitive, "description">(
    this,
    "description"
  )

  get tag() {
    return this.args.render ?? "p"
  }

  <template>
    <Consume @key={{PopoverContext}} as |context|>
      {{#let
        (this.description.of context.data) (element this.tag)
        as |description Tag|
      }}
        {{#if description.isPresent}}
          <Tag {{part description}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * A button inside the popover that closes it.
 * @experimental
 */
class PopoverClose extends Component<{
  Element: HTMLElement
  Args: RenderArgs
  Blocks: { default: [] }
}> {
  close = usePartOf<PopoverPrimitive, "close">(this, "close")

  get tag() {
    return this.args.render ?? "button"
  }

  get type() {
    return this.tag === "button" ? "button" : undefined
  }

  <template>
    <Consume @key={{PopoverContext}} as |context|>
      {{#let (this.close.of context.data) (element this.tag) as |close Tag|}}
        {{#if close.isPresent}}
          <Tag type={{this.type}} {{part close}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * An arrow that points at the trigger from the popover's edge.
 * @experimental
 */
class PopoverArrow extends Component<{
  Element: HTMLElement
  Args: RenderArgs
}> {
  arrow = usePartOf<PopoverPrimitive, "arrow">(this, "arrow")

  get tag() {
    return this.args.render ?? "div"
  }

  <template>
    <Consume @key={{PopoverContext}} as |context|>
      {{#let (this.arrow.of context.data) (element this.tag) as |arrow Tag|}}
        {{#if arrow.isPresent}}
          <Tag {{part arrow}} ...attributes></Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * A popup with its own content, opened by a button. Its parts are
 * `Popover.Trigger`, `Popover.Content`, `Popover.Title`,
 * `Popover.Description`, `Popover.Close` and `Popover.Arrow`. Without a top
 * layer, or with `@container`, the content renders into a container.
 * @experimental
 */
class Popover extends Component<{
  Args: PopoverOptions & {
    /** Renders the popup into this element instead of in place. */
    container?: Container
  }
  Blocks: { default: [] }
}> {
  static Trigger = PopoverTrigger
  static Content = PopoverContent
  static Title = PopoverTitle
  static Description = PopoverDescription
  static Close = PopoverClose
  static Arrow = PopoverArrow

  handle = usePrimitive(this, popover, () => argsOf(this.args, "container"))

  root = (() => {
    const args = this.args
    return {
      get container() {
        return args.container
      },
    }
  })()

  <template>
    <Provide @data={{this.handle}} @key={{PopoverContext}} @element={{false}}>
      <Provide
        @data={{this.root}}
        @key={{PopoverContainer}}
        @element={{false}}
      >
        {{yield}}
      </Provide>
    </Provide>
  </template>
}

export { createPopoverController } from "@ui-sdk/core/popover"
export type {
  PopoverApi,
  PopoverArrowState,
  PopoverContentProps,
  PopoverContentState,
  PopoverController,
  PopoverDismissReason,
  PopoverFinalFocus,
  PopoverInitialFocus,
  PopoverOpenChangeReason,
  PopoverOptions,
  PopoverPayloadChangeReason,
  PopoverPrimitive,
  PopoverShortcutProps,
  PopoverShortcutState,
  PopoverTriggerProps,
  PopoverTriggerState,
} from "@ui-sdk/core/popover"

export {
  Popover,
  PopoverArrow,
  PopoverClose,
  PopoverContent,
  PopoverDescription,
  PopoverTitle,
  PopoverTrigger,
}
