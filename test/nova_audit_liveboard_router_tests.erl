-module(nova_audit_liveboard_router_tests).

-include_lib("eunit/include/eunit.hrl").

default_log_route_test() ->
    [#{routes := Routes}] = nova_audit_liveboard_router:routes(dev),
    ?assertMatch(
        [{"/audit", _, #{methods := [get]}}],
        [R || {"/audit", _, _} = R <- Routes]
    ).
