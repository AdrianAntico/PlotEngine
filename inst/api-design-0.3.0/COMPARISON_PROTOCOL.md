# Working API design comparison0.3.0

All candidates share one backend and the exact qualified0.2.0 renderer, data helpers, chart constructors and theme presets. They are disposable front ends rather than public exports or a replacement owner contract.

A exposes ordinary named parameters and uses R named-list/do.call reuse. B keeps chart constructors small and uses typed, discoverable configuration components. C promotes common parameters and gives explicit direct settings precedence over reusable configuration (including explicit NULL removal).

Hard gates: all eight representative tasks must produce the same admitted values/roles and required visible settings; invalid/conflicting settings must refuse and recover; caller objects/envelopes must remain unchanged; advanced family options must remain available. No candidate receives credit for a shared backend failure.

Compare task success, code/configuration burden, discoverability through actual formal arguments and installed help, parameter consistency, customization completeness, reuse/override/error recovery, extensibility and implementation complexity. Code length/function counts are descriptive only. Do not assume hybrid wins. Selection requires recorded task evidence and independent engineering replay. No human preference,novice task-completion,accessibility or performance conclusion follows without such study.

Ordinary configuration helpers compile leaf presentation settings behind the API; users need not hand-author native ECharts objects. Advanced native_series is deliberate native access, still subject to unchanged series/family structural admission. The eventual integrated implementation will use qualified Grok option infrastructure and Dots data-parameter boundary; the current trial adapter does not freeze unfinished owner interfaces.
