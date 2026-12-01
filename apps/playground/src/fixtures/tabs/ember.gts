import { on } from "@ember/modifier"
import { trackedObject } from "@ember/reactive/collections"
import { renderComponent } from "@ember/renderer"
import { createTabsController, Tabs } from "@ui-sdk/ember/tabs"
import { indicatorOptions, tabsOptions } from "tests/fixtures/page.ts"
import { tabsFixture } from "tests/fixtures/tabs.ts"

const controller = createTabsController()
const { cancel, keepMounted, defaultValue, activation, orientation } =
  tabsOptions()
const { followHover } = indicatorOptions()
const last = trackedObject({ action: "" })

function onValueChange(value: string | null, details: { cancel: () => void }) {
  if (value === cancel) {
    return details.cancel()
  }
  last.action = value ?? ""
}

const showNotifications = () => controller.select("notifications")

const Fixture = <template>
  <div class="fixture">
    <button type="button">Before</button>
    <Tabs
      class="tabs"
      @defaultValue={{defaultValue}}
      @activation={{activation}}
      @orientation={{orientation}}
      @controller={{controller}}
      @onValueChange={{onValueChange}}
    >
      <Tabs.List class="tablist" aria-label={{tabsFixture.label}}>
        {{#each tabsFixture.tabs key="value" as |tab|}}
          <Tabs.Tab class="tab" @value={{tab.value}} @disabled={{tab.disabled}}>
            {{tab.label}}
          </Tabs.Tab>
        {{/each}}
        <Tabs.Indicator class="indicator" @followHover={{followHover}} />
      </Tabs.List>
      {{#each tabsFixture.tabs key="value" as |tab|}}
        <Tabs.Panel
          class="panel"
          @value={{tab.value}}
          @keepMounted={{keepMounted}}
        >
          {{tab.content}}
          {{#if tab.field}}
            <label>{{tab.field}} <input type="password" /></label>
          {{/if}}
        </Tabs.Panel>
      {{/each}}
    </Tabs>
    <button type="button">After</button>
    <output role="status" aria-label="Last action">{{last.action}}</output>
    <button type="button" {{on "click" showNotifications}}>
      Show notifications
    </button>
  </div>
</template>

function mount(root: HTMLElement) {
  renderComponent(Fixture, { into: root })
}

export { mount }
