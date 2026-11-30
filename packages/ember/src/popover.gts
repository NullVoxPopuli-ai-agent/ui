import Component from "@glimmer/component"
import type { WithBoundArgs } from "@glint/template"
import {
  popover,
  type PopoverContentProps,
  type PopoverOptions,
  type PopoverPrimitive,
  type PopoverTriggerProps,
} from "@ui-sdk/core/popover"
import { portalTarget } from "@ui-sdk/core/renderer"
import {
  argsOf,
  nextId,
  part,
  usePart,
  usePrimitive,
  type PartBinding,
  type PrimitiveHandle,
} from "./use-primitive.ts"

type Handle = PrimitiveHandle<PopoverPrimitive>
type Container = Element | DocumentFragment | null | undefined

/**
 * The button that opens the popover.
 * @experimental
 */
class PopoverTrigger extends Component<{
  Element: HTMLButtonElement
  Args: Omit<PopoverTriggerProps, "controller"> & { handle: Handle }
  Blocks: { default: [] }
}> {
  trigger = usePart(this, this.args.handle, "trigger", () =>
    Object.assign(argsOf(this.args, "handle"), { id: this.id })
  )
  id = nextId()

  <template>
    <button type="button" {{part this.trigger}} ...attributes>{{yield}}</button>
  </template>
}

const ContentElement = <template>
  <div {{part @binding}} ...attributes>{{yield}}</div>
</template> satisfies import("@ember/component/template-only").TOC<{
  Element: HTMLDivElement
  Args: { binding: PartBinding<PopoverPrimitive, "content"> }
  Blocks: { default: [] }
}>

/**
 * The panel itself, positioned against its trigger, named by its title and
 * described by its description. It's in the page while it's shown.
 * @experimental
 */
class PopoverContent extends Component<{
  Element: HTMLDivElement
  Args: PopoverContentProps & {
    handle: Handle
    /** Renders the popup into this element instead of in place. */
    container?: Container
  }
  Blocks: { default: [] }
}> {
  content = usePart(this, this.args.handle, "content", () => {
    const props = argsOf(this.args, "handle")
    delete (props as { container?: Container }).container
    return props
  })

  get target() {
    // Ember renders into an element or a shadow root.
    return this.args.inline
      ? null
      : (portalTarget(this.args.container) as Element | ShadowRoot | null)
  }

  <template>
    {{#if this.content.isPresent}}
      {{#if this.target}}
        {{#in-element this.target insertBefore=null}}
          <ContentElement @binding={{this.content}} ...attributes>
            {{yield}}
          </ContentElement>
        {{/in-element}}
      {{else}}
        <ContentElement @binding={{this.content}} ...attributes>
          {{yield}}
        </ContentElement>
      {{/if}}
    {{/if}}
  </template>
}

/**
 * The popover's title, which names it.
 * @experimental
 */
class PopoverTitle extends Component<{
  Element: HTMLHeadingElement
  Args: { handle: Handle }
  Blocks: { default: [] }
}> {
  title = usePart(this, this.args.handle, "title")

  <template>
    <h2 {{part this.title}} ...attributes>{{yield}}</h2>
  </template>
}

/**
 * Text that describes the popover.
 * @experimental
 */
class PopoverDescription extends Component<{
  Element: HTMLParagraphElement
  Args: { handle: Handle }
  Blocks: { default: [] }
}> {
  description = usePart(this, this.args.handle, "description")

  <template>
    <p {{part this.description}} ...attributes>{{yield}}</p>
  </template>
}

/**
 * A button inside the popover that closes it.
 * @experimental
 */
class PopoverClose extends Component<{
  Element: HTMLButtonElement
  Args: { handle: Handle }
  Blocks: { default: [] }
}> {
  close = usePart(this, this.args.handle, "close")

  <template>
    <button type="button" {{part this.close}} ...attributes>{{yield}}</button>
  </template>
}

/**
 * An arrow that points at the trigger from the popover's edge.
 * @experimental
 */
class PopoverArrow extends Component<{
  Element: HTMLDivElement
  Args: { handle: Handle }
}> {
  arrow = usePart(this, this.args.handle, "arrow")

  <template>
    <div {{part this.arrow}} ...attributes></div>
  </template>
}

/**
 * A popup with its own content, opened by a button. It yields its parts.
 * Without a top layer, or with `@container`, the content renders into a
 * container.
 * @experimental
 */
class Popover extends Component<{
  Args: PopoverOptions & {
    /** Renders the popup into this element instead of in place. */
    container?: Container
  }
  Blocks: {
    default: [
      {
        Trigger: WithBoundArgs<typeof PopoverTrigger, "handle">
        Content: WithBoundArgs<typeof PopoverContent, "handle">
        Title: WithBoundArgs<typeof PopoverTitle, "handle">
        Description: WithBoundArgs<typeof PopoverDescription, "handle">
        Close: WithBoundArgs<typeof PopoverClose, "handle">
        Arrow: WithBoundArgs<typeof PopoverArrow, "handle">
      },
    ]
  }
}> {
  handle = usePrimitive(this, popover, () => argsOf(this.args, "container"))

  <template>
    {{yield
      (hash
        Trigger=(component PopoverTrigger handle=this.handle)
        Content=(component
          PopoverContent handle=this.handle container=@container
        )
        Title=(component PopoverTitle handle=this.handle)
        Description=(component PopoverDescription handle=this.handle)
        Close=(component PopoverClose handle=this.handle)
        Arrow=(component PopoverArrow handle=this.handle)
      )
    }}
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
