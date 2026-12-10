# Agent Guide — laravelv/session

Standalone, zero-dependency session package: `Session` plus the signed-cookie
`SessionCodec`. Keep the surface minimal and string-based; drivers
(file/database/Redis) in the framework must preserve these semantics. The
framework (`laravelv/laravel`) imports this package as `laravelv.session`
and aliases the types in `session_compat.v`.

Verify: `v vet . && v test .` (plus stock 0.5.3 loop before push).
