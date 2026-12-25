-module(nova_audit_liveboard_main_controller_tests).

-include_lib("eunit/include/eunit.hrl").

index_test_() ->
    {setup, fun start/0, fun stop/1, [fun unknown_log/0, fun known_log/0]}.

start() ->
    _ = application:load(nova_audit),
    ok = application:set_env(nova_audit, logs, #{known_log => #{adapter => nova_audit_log}}),
    {ok, Apps} = application:ensure_all_started(nova_audit),
    Apps.

stop(Apps) ->
    [application:stop(A) || A <- lists:reverse(Apps)],
    application:unset_env(nova_audit, logs).

unknown_log() ->
    Name = ~"liveboard_never_an_atom_7f3a",
    ?assertEqual({status, 404}, nova_audit_liveboard_main_controller:index(req(Name))),
    ?assertError(badarg, binary_to_existing_atom(Name)).

known_log() ->
    {ok, Vars} = nova_audit_liveboard_main_controller:index(req(~"known_log")),
    ?assertEqual(~"known_log", proplists:get_value(log_name, Vars)).

req(Name) ->
    #{bindings => #{log_name => Name}, qs => ~""}.
