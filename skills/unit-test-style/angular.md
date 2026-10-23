# Angular specifics

Read this after SKILL.md when the spec under work uses TestBed or renders a component template.

## Component specs are DOM-driven

Tests never touch `fixture.componentInstance`, neither the component under test nor a test host, neither to arrange nor to assert. Instance access couples the spec to the class shape instead of to what a user sees.

- **Arrange** through inputs passed to `setup()` (applied with `fixture.componentRef.setInput(...)` inside setup, never mid-test), through faked injected services, or by driving the rendered UI: click a button, type into a field.
- **Assert** on rendered DOM (`data-testid` lookups, `toHaveTextContent`, class checks) or on collaborator spies (`HttpTestingController`, service method spies).
- Do not call the component's own public methods or mutate its state to fake a situation. If a child auto-selects a value on init from an injected service, seed the fake service instead of calling the selection method. The only acceptable fallback is a code path the UI deliberately makes unreachable, such as a validator branch for an option the picker never offers.
- A ControlValueAccessor's value is observed through a probe element in a host template, for example `@if (control.value; as file) { <span data-testid="control-value-probe">{{ file.name }}</span> }`.
- Host-state variants are separate host component classes (`HostWithoutUploadUrlComponent`, `HostWithAttachedFileComponent`), never runtime mutation of one shared host.

## Selecting elements

Select by `data-testid` through one shared helper, so every spec reads the same way and a renamed CSS class or restructured template never breaks a test. Flag in review:

- Raw `document.querySelector`.
- `fixture.debugElement.query(By.css(...))` or `By.directive(...)` used directly in a spec.
- CSS class or tag selectors where a `data-testid` lookup belongs.

Add a `data-testid` to the element under test rather than selecting by directive type. Select by directive only when a test id genuinely cannot be added, such as a third-party element you do not control.

Interactions with design-system children (dropdowns rendering into an overlay, steppers that need synthetic key events, OTP inputs that need per-digit events) belong in shared test helpers, written once. A spec that hand-rolls such an interaction is a sign the helper is missing, not a licence for a one-off.

## Providers

Provide only what the component under test and the children and pipes in its template actually inject: one fake per injected service, plus `provideHttpClient()` and `provideHttpClientTesting()` when HTTP is involved. Do not use a kitchen-sink provider that drags the whole application's import graph into one spec. A `NullInjectorError` names the missing token.

- Fakes are complete: every public member of the real service is present on the fake, so a faked service never needs its own dependencies provided.
- Pass overrides to a fake only for a non-default value. Read the fake's defaults first; most members already hold a stub.
- Do not re-import a standalone component's own imports in `configureTestingModule`. The component declares them.
- A spec for a service or store returns `TestBed.inject(TheService)` from `setup()` and nothing else.
