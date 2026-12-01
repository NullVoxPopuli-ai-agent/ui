import Component from "@glimmer/component"
import {
  collapsible,
  type CollapsibleOptions,
  type CollapsiblePanelProps,
  type CollapsiblePrimitive,
  type CollapsibleState,
} from "@ui-sdk/core/collapsible"
import { Consume, Provide } from "ember-primitives/dom-context"
import {
  argsOf,
  contextKey,
  part,
  usePart,
  usePartOf,
  usePrimitive,
  type PrimitiveHandle,
  type RenderArgs,
} from "./use-primitive.ts"

const CollapsibleContext = contextKey<PrimitiveHandle<CollapsiblePrimitive>>(
  "CollapsibleContext"
)

/**
 * The button that opens and closes the panel. It says whether the panel is open with `aria-expanded`.
 * @experimental
 */
class CollapsibleTrigger extends Component<{
  Element: HTMLElement
  Args: RenderArgs
  Blocks: { default: [] }
}> {
  trigger = usePartOf<CollapsiblePrimitive, "trigger">(this, "trigger")

  get tag() {
    return this.args.render ?? "button"
  }

  get type() {
    return this.tag === "button" ? "button" : undefined
  }

  <template>
    <Consume @key={{CollapsibleContext}} as |context|>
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
 * The content the trigger shows and hides. Closed, it leaves the page unless `@keepMounted` or
 * `@hiddenUntilFound` keeps it.
 * @experimental
 */
class CollapsiblePanel extends Component<{
  Element: HTMLElement
  Args: CollapsiblePanelProps & RenderArgs
  Blocks: { default: [] }
}> {
  panel = usePartOf<CollapsiblePrimitive, "panel">(this, "panel", () =>
    argsOf(this.args, "render")
  )

  get tag() {
    return this.args.render ?? "div"
  }

  <template>
    <Consume @key={{CollapsibleContext}} as |context|>
      {{#let (this.panel.of context.data) (element this.tag) as |panel Tag|}}
        {{#if panel.isPresent}}
          <Tag {{part panel}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * A panel of content that a button shows and hides. Its parts are
 * `Collapsible.Trigger` and `Collapsible.Panel`.
 * @experimental
 */
class Collapsible extends Component<{
  Element: HTMLElement
  Args: CollapsibleOptions & RenderArgs
  Blocks: { default: [CollapsibleState] }
}> {
  static Trigger = CollapsibleTrigger
  static Panel = CollapsiblePanel

  handle = usePrimitive(this, collapsible, () => argsOf(this.args, "render"))
  root = usePart(this, this.handle, "root")

  get tag() {
    return this.args.render ?? "div"
  }

  <template>
    {{#let (element this.tag) as |Tag|}}
      <Tag {{part this.root}} ...attributes>
        <Provide
          @data={{this.handle}}
          @key={{CollapsibleContext}}
          @element={{false}}
        >
          {{yield this.root.state}}
        </Provide>
      </Tag>
    {{/let}}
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
