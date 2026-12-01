import Component from "@glimmer/component"
import {
  tabs,
  type TabsIndicatorProps,
  type TabsOptions,
  type TabsPanelProps,
  type TabsPrimitive,
  type TabsState,
  type TabsTabProps,
  type TabsTabState,
} from "@ui-sdk/core/tabs"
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

const TabsContext = contextKey<PrimitiveHandle<TabsPrimitive>>("TabsContext")

/**
 * The row of tabs, a tablist with one tab stop and arrow keys between its tabs.
 * @experimental
 */
class TabsList extends Component<{
  Element: HTMLElement
  Args: RenderArgs
  Blocks: { default: [] }
}> {
  list = usePartOf<TabsPrimitive, "list">(this, "list")

  get tag() {
    return this.args.render ?? "div"
  }

  <template>
    <Consume @key={{TabsContext}} as |context|>
      {{#let (this.list.of context.data) (element this.tag) as |list Tag|}}
        {{#if list.isPresent}}
          <Tag {{part list}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * A tab. Selecting it shows the panel with the same `@value`.
 * @experimental
 */
class TabsTab extends Component<{
  Element: HTMLElement
  Args: TabsTabProps & RenderArgs
  Blocks: { default: [TabsTabState] }
}> {
  tab = usePartOf<TabsPrimitive, "tab">(this, "tab", () =>
    argsOf(this.args, "render")
  )

  get tag() {
    return this.args.render ?? "button"
  }

  get type() {
    return this.tag === "button" ? "button" : undefined
  }

  <template>
    <Consume @key={{TabsContext}} as |context|>
      {{#let (this.tab.of context.data) (element this.tag) as |tab Tag|}}
        {{#if tab.isPresent}}
          <Tag type={{this.type}} {{part tab}} ...attributes>{{yield
              tab.state
            }}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * Marks the selected tab. Its box comes from the `--active-tab-*` variables, measured from the tab list.
 * @experimental
 */
class TabsIndicator extends Component<{
  Element: HTMLElement
  Args: TabsIndicatorProps & RenderArgs
}> {
  indicator = usePartOf<TabsPrimitive, "indicator">(this, "indicator", () =>
    argsOf(this.args, "render")
  )

  get tag() {
    return this.args.render ?? "span"
  }

  <template>
    <Consume @key={{TabsContext}} as |context|>
      {{#let
        (this.indicator.of context.data) (element this.tag)
        as |indicator Tag|
      }}
        {{#if indicator.isPresent}}
          <Tag {{part indicator}} ...attributes></Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * The content of the tab with the same `@value`, in the page while that tab
 * is selected, or always with `@keepMounted`.
 * @experimental
 */
class TabsPanel extends Component<{
  Element: HTMLElement
  Args: TabsPanelProps & RenderArgs
  Blocks: { default: [] }
}> {
  panel = usePartOf<TabsPrimitive, "panel">(this, "panel", () =>
    argsOf(this.args, "render")
  )

  get tag() {
    return this.args.render ?? "div"
  }

  <template>
    <Consume @key={{TabsContext}} as |context|>
      {{#let (this.panel.of context.data) (element this.tag) as |panel Tag|}}
        {{#if panel.isPresent}}
          <Tag {{part panel}} ...attributes>{{yield}}</Tag>
        {{/if}}
      {{/let}}
    </Consume>
  </template>
}

/**
 * Layered sections of content, one shown at a time. Its parts are
 * `Tabs.List`, `Tabs.Tab`, `Tabs.Indicator` and `Tabs.Panel`.
 * @experimental
 */
class Tabs extends Component<{
  Element: HTMLElement
  Args: TabsOptions & RenderArgs
  Blocks: { default: [TabsState] }
}> {
  static List = TabsList
  static Tab = TabsTab
  static Indicator = TabsIndicator
  static Panel = TabsPanel

  handle = usePrimitive(this, tabs, () => argsOf(this.args, "render"))
  root = usePart(this, this.handle, "root")

  get tag() {
    return this.args.render ?? "div"
  }

  <template>
    {{#let (element this.tag) as |Tag|}}
      <Tag {{part this.root}} ...attributes>
        <Provide @data={{this.handle}} @key={{TabsContext}} @element={{false}}>
          {{yield this.root.state}}
        </Provide>
      </Tag>
    {{/let}}
  </template>
}

export { createTabsController } from "@ui-sdk/core/tabs"
export type {
  TabsApi,
  TabsChangeOptions,
  TabsController,
  TabsDirection,
  TabsIndicatorProps,
  TabsIndicatorState,
  TabsListState,
  TabsOptions,
  TabsOrientation,
  TabsPanelProps,
  TabsPanelState,
  TabsPrimitive,
  TabsState,
  TabsTabIconProps,
  TabsTabIconState,
  TabsTabProps,
  TabsTabState,
  TabsValueChangeReason,
} from "@ui-sdk/core/tabs"

export { Tabs, TabsIndicator, TabsList, TabsPanel, TabsTab }
