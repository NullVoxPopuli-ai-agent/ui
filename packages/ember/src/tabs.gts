import Component from "@glimmer/component"
import type { WithBoundArgs } from "@glint/template"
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
import {
  argsOf,
  part,
  usePart,
  usePrimitive,
  type PrimitiveHandle,
} from "./use-primitive.ts"

type Handle = PrimitiveHandle<TabsPrimitive>

/**
 * The row of tabs, a tablist with one tab stop and arrow keys between its tabs.
 * @experimental
 */
class TabsList extends Component<{
  Element: HTMLDivElement
  Args: { handle: Handle }
  Blocks: { default: [] }
}> {
  list = usePart(this, this.args.handle, "list")

  <template>
    <div {{part this.list}} ...attributes>{{yield}}</div>
  </template>
}

/**
 * A tab. Selecting it shows the panel with the same `@value`.
 * @experimental
 */
class TabsTab extends Component<{
  Element: HTMLButtonElement
  Args: TabsTabProps & { handle: Handle }
  Blocks: { default: [TabsTabState] }
}> {
  tab = usePart(this, this.args.handle, "tab", () =>
    argsOf(this.args, "handle")
  )

  <template>
    <button type="button" {{part this.tab}} ...attributes>{{yield
        this.tab.state
      }}</button>
  </template>
}

/**
 * Marks the selected tab. Its box comes from the `--active-tab-*` variables, measured from the tab list.
 * @experimental
 */
class TabsIndicator extends Component<{
  Element: HTMLSpanElement
  Args: TabsIndicatorProps & { handle: Handle }
}> {
  indicator = usePart(this, this.args.handle, "indicator", () =>
    argsOf(this.args, "handle")
  )

  <template>
    <span {{part this.indicator}} ...attributes></span>
  </template>
}

/**
 * The content of the tab with the same `@value`, in the page while that tab
 * is selected, or always with `@keepMounted`.
 * @experimental
 */
class TabsPanel extends Component<{
  Element: HTMLDivElement
  Args: TabsPanelProps & { handle: Handle }
  Blocks: { default: [] }
}> {
  panel = usePart(this, this.args.handle, "panel", () =>
    argsOf(this.args, "handle")
  )

  <template>
    {{#if this.panel.isPresent}}
      <div {{part this.panel}} ...attributes>{{yield}}</div>
    {{/if}}
  </template>
}

/**
 * Layered sections of content, one shown at a time. It yields its list, tabs,
 * indicator and panels.
 * @experimental
 */
class Tabs extends Component<{
  Element: HTMLDivElement
  Args: TabsOptions
  Blocks: {
    default: [
      {
        List: WithBoundArgs<typeof TabsList, "handle">
        Tab: WithBoundArgs<typeof TabsTab, "handle">
        Indicator: WithBoundArgs<typeof TabsIndicator, "handle">
        Panel: WithBoundArgs<typeof TabsPanel, "handle">
        state: TabsState
      },
    ]
  }
}> {
  handle = usePrimitive(this, tabs, () => argsOf(this.args))
  root = usePart(this, this.handle, "root")

  <template>
    <div {{part this.root}} ...attributes>
      {{yield
        (hash
          List=(component TabsList handle=this.handle)
          Tab=(component TabsTab handle=this.handle)
          Indicator=(component TabsIndicator handle=this.handle)
          Panel=(component TabsPanel handle=this.handle)
          state=this.root.state
        )
      }}
    </div>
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
