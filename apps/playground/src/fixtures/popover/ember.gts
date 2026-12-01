import { on } from "@ember/modifier"
import { trackedObject } from "@ember/reactive/collections"
import { renderComponent } from "@ember/renderer"
import { createPopoverController, Popover } from "@ui-sdk/ember/popover"
import {
  popoverContentOptions,
  popoverFixture,
  popoverOptions,
  popoverParts,
} from "tests/fixtures/popover.ts"

const controller = createPopoverController()
const {
  container,
  defaultOpen,
  modal,
  openOnHover,
  delay,
  closeDelay,
  dismissible,
  onDismissAttempt,
} = popoverOptions() as ReturnType<typeof popoverOptions> & {
  container?: HTMLElement | null
  defaultOpen?: boolean
  modal?: boolean | "trap-focus"
  openOnHover?: boolean
  delay?: number
  closeDelay?: number
  dismissible?: boolean
  onDismissAttempt?: (details: { reason: string }) => void
}
const { side, align, initialFocus, inline } = popoverContentOptions() as {
  side?: "top" | "bottom" | "left" | "right"
  align?: "start" | "center" | "end"
  initialFocus?: "content" | "none"
  inline?: boolean
}
const parts = popoverParts()
const last = trackedObject({ action: "", triggerShown: true })

const save = () => (last.action = "save")
const archive = () => (last.action = "archive")
const removeTrigger = () => (last.triggerShown = false)
const openWithController = () => controller.open()

const Fixture = <template>
  <div class="fixture">
    <button type="button">Before</button>
    <Popover
      @defaultOpen={{defaultOpen}}
      @modal={{modal}}
      @openOnHover={{openOnHover}}
      @delay={{delay}}
      @closeDelay={{closeDelay}}
      @dismissible={{dismissible}}
      @onDismissAttempt={{onDismissAttempt}}
      @controller={{controller}}
      @container={{container}}
    >
      {{#if last.triggerShown}}
        <Popover.Trigger>{{popoverFixture.trigger}}</Popover.Trigger>
      {{/if}}
      <Popover.Content
        class="popup"
        @sideOffset={{8}}
        @side={{side}}
        @align={{align}}
        @initialFocus={{initialFocus}}
        @inline={{inline}}
      >
        <Popover.Arrow class="arrow" />
        {{#if parts.title}}
          <Popover.Title class="title">{{popoverFixture.title}}</Popover.Title>
        {{/if}}
        <Popover.Description
          class="description"
        >{{popoverFixture.description}}</Popover.Description>
        <label class="field">
          {{popoverFixture.field}}
          <input value={{popoverFixture.defaultValue}} />
        </label>
        <div class="actions">
          <button
            type="button"
            {{on "click" save}}
          >{{popoverFixture.action}}</button>
          <Popover.Close>{{popoverFixture.close}}</Popover.Close>
          {{#if parts.removable}}
            <button type="button" {{on "click" removeTrigger}}>
              {{popoverFixture.remove}}
            </button>
          {{/if}}
        </div>
        {{#if parts.nested}}
          <Popover>
            <Popover.Trigger>{{popoverFixture.nested.trigger}}</Popover.Trigger>
            <Popover.Content class="popup">
              <Popover.Title class="title">{{popoverFixture.nested.title}}</Popover.Title>
              <button type="button" {{on "click" archive}}>
                {{popoverFixture.nested.action}}
              </button>
            </Popover.Content>
          </Popover>
        {{/if}}
      </Popover.Content>
    </Popover>
    <button type="button">After</button>
    <output role="status" aria-label="Last action">{{last.action}}</output>
    <button type="button" {{on "click" openWithController}}>
      Open with controller
    </button>
  </div>
</template>

function mount(root: HTMLElement) {
  renderComponent(Fixture, { into: root })
}

export { mount }
