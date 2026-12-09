# laravelv/session

[![CI](https://github.com/laravelv/session/actions/workflows/ci.yml/badge.svg)](https://github.com/laravelv/session/actions/workflows/ci.yml) [![Version](https://img.shields.io/github/v/tag/laravelv/session)](https://github.com/laravelv/session/releases)

Session store for Laravel V (`import laravelv.session`). In-memory string
map with `put / get / has / forget / flush` plus a random session id
(`sid_of` / `rotate_sid` for fixation protection) and the signed-cookie
transport (`SessionCodec`). File/database/Redis drivers and the flash/form
helpers build on this surface in the framework (`laravelv/laravel`).

## Install

```sh
mkdir -p .vmodules/laravelv
git clone https://github.com/laravelv/session .vmodules/laravelv/session
git -C .vmodules/laravelv/session checkout v0.6.0
```

## Use

```v
import laravelv.session

mut s := session.new_session()
s.put('user', 'alice')
user := s.get('user') or { 'guest' }
```

## License

MIT — see [LICENSE](LICENSE).
