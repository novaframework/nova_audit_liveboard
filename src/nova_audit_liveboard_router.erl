-module(nova_audit_liveboard_router).
-moduledoc """
Default router for `nova_audit_liveboard`.

Exposes three routes under the empty prefix:

- `GET /audit/:log_name` -- the audit panel, scoped to a log.
- `GET /audit`           -- the audit panel for the `default_log` app env.
- `GET /heartbeat`       -- readiness probe.

To mount as a panel inside another Nova app, reference the controller
directly with whatever prefix you want:

```erlang
%% In the consumer's nova_router module:
routes(_Env) ->
    [#{
        prefix => "/admin",
        security => fun my_app_auth:require_admin/1,
        routes => [
            {"/audit/:log_name",
             fun nova_audit_liveboard_main_controller:index/1,
             #{methods => [get]}}
        ]
    }].
```

Standalone use: hit `/audit/<log_name>`, or set `default_log` in the
`nova_audit_liveboard` app env and hit `/audit`.
""".

-behaviour(nova_router).

-export([routes/1]).

-doc """
Routes for standalone use: `GET /audit/:log_name` and `GET /audit`, both
handled by `nova_audit_liveboard_main_controller:index/1`, and
`GET /heartbeat`, which answers 200. All are mounted without security for
every environment.
""".
-spec routes(atom()) -> [map()].
routes(_Environment) ->
    [
        #{
            prefix => "",
            security => false,
            routes => [
                {"/audit/:log_name", fun nova_audit_liveboard_main_controller:index/1, #{
                    methods => [get]
                }},
                {"/audit", fun nova_audit_liveboard_main_controller:index/1, #{methods => [get]}},
                {"/heartbeat", fun(_) -> {status, 200} end, #{methods => [get]}}
            ]
        }
    ].
