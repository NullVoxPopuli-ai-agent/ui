import Component from "@glimmer/component"
import type { WithBoundArgs } from "@glint/template"
import {
  collapsible,
  type CollapsibleOptions,
  type CollapsiblePanelProps,
  type CollapsiblePrimitive,
  type CollapsibleState,
} from "@ui-sdk/core/collapsible"
import {
  argsOf,
  part,
  usePart,
  usePrimitive,
  type PrimitiveHandle,
} from "./use-primitive.ts"

type Handle = PrimitiveHandle<CollapsiblePrimitive>

/**
 * The button that opens and closes the panel. It says whether the panel is open with `aria-expanded`.
 * @experimental
 */
class CollapsibleTrigger extends Component<{
  Element: HTMLButtonElement
  Args: { handle: Handle }
  Blocks: { default: [] }
}> {
  trigger = usePart(this, this.args.handle, "trigger")

  <template>
    <button type="button" {{part this.trigger}} ...attributes>{{yield}}</button>
  </template>
}

/**
 * The content the trigger shows and hides. Closed, it leaves the page unless `@keepMounted` or
 * `@hiddenUntilFound` keeps it.
 * @experimental
 */
class CollapsiblePanel extends Component<{
  Element: HTMLDivElement
  Args: CollapsiblePanelProps & { handle: Handle }
  Blocks: { default: [] }
}> {
  panel = usePart(this, this.args.handle, "panel", () => ({
    keepMounted: this.args.keepMounted,
    hiddenUntilFound: this.args.hiddenUntilFound,
  }))

  <template>
    {{#if this.panel.isPresent}}
      <div {{part this.panel}} ...attributes>{{yield}}</div>
    {{/if}}
  </template>
}

/**
 * A panel of content that a button shows and hides. It yields its trigger and panel.
 * @experimental
 */
class Collapsible extends Component<{
  Element: HTMLDivElement
  Args: CollapsibleOptions
  Blocks: {
    default: [
      {
        Trigger: WithBoundArgs<typeof CollapsibleTrigger, "handle">
        Panel: WithBoundArgs<typeof CollapsiblePanel, "handle">
        state: CollapsibleState
      },
    ]
  }
}> {
  handle = usePrimitive(this, collapsible, () => argsOf(this.args))
  root = usePart(this, this.handle, "root")

  <template>
    <div {{part this.root}} ...attributes>
      {{yield
        (hash
          Trigger=(component CollapsibleTrigger handle=this.handle)
          Panel=(component CollapsiblePanel handle=this.handle)
          state=this.root.state
        )
      }}
    </div>
  </template>
}

export { createCollapsibleController } from "@ui-sdk/core/collapsible"
export type {
  CollapsibleApi,
  CollapsibleChangeOptions,
  CollapsibleController,
  CollapsibleOpenChangeReason,
  CollapsibleOptions,
  CollapsiblePanelProps,
  CollapsiblePanelState,
  CollapsiblePrimitive,
  CollapsibleState,
  CollapsibleTriggerProps,
  CollapsibleTriggerState,
} from "@ui-sdk/core/collapsible"

export { Collapsible, CollapsiblePanel, CollapsibleTrigger }
