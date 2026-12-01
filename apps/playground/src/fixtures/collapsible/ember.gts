import { on } from "@ember/modifier"
import { renderComponent } from "@ember/renderer"
import { trackedObject } from "@ember/reactive/collections"
import {
  Collapsible,
  createCollapsibleController,
} from "@ui-sdk/ember/collapsible"
import { collapsibleFixture as fixture } from "tests/fixtures/collapsible.ts"
import { collapsibleOptions } from "tests/fixtures/page.ts"

const controller = createCollapsibleController()
const { cancel, keepMounted, hiddenUntilFound, defaultOpen, disabled } =
  collapsibleOptions()
const last = trackedObject({ action: "", reason: "", source: "", complete: "" })

function onOpenChange(
  open: boolean,
  details: { reason: string; source: string; cancel: () => void }
) {
  if (cancel === (open ? "open" : "close")) {
    return details.cancel()
  }
  last.action = open ? "open" : "closed"
  last.reason = details.reason
  last.source = details.source
}

function onOpenChangeComplete(open: boolean) {
  last.complete = open ? "open" : "closed"
}

const closePanel = () => controller.close()
const togglePanel = () => controller.toggle()

const Fixture = <template>
  <div class="fixture">
    <button type="button">Before</button>
    <Collapsible
      class="collapsible"
      @defaultOpen={{defaultOpen}}
      @disabled={{disabled}}
      @controller={{controller}}
      @onOpenChange={{onOpenChange}}
      @onOpenChangeComplete={{onOpenChangeComplete}}
    >
      <Collapsible.Trigger class="collapsible-trigger">{{fixture.trigger}}</Collapsible.Trigger>
      <Collapsible.Panel
        class="collapsible-panel"
        @keepMounted={{keepMounted}}
        @hiddenUntilFound={{hiddenUntilFound}}
      >
        <p>{{fixture.content}}</p>
        <label>{{fixture.field}} <input /></label>
        <button
          type="button"
          {{on "click" closePanel}}
        >{{fixture.close}}</button>
      </Collapsible.Panel>
    </Collapsible>
    <button type="button">After</button>
    <output role="status" aria-label="Last action">{{last.action}}</output>
    <output aria-label="Last reason">{{last.reason}}</output>
    <output aria-label="Last source">{{last.source}}</output>
    <output aria-label="Last completed">{{last.complete}}</output>
    <button
      type="button"
      {{on "click" togglePanel}}
    >{{fixture.controller}}</button>
  </div>
</template>

function mount(root: HTMLElement) {
  renderComponent(Fixture, { into: root })
}

export { mount }
