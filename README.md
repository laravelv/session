# laravelv/session

[![CI](https://github.com/laravelv/session/actions/workflows/ci.yml/badge.svg)](https://github.com/laravelv/session/actions/workflows/ci.yml) [![Version](https://img.shields.io/github/v/tag/laravelv/session)](https://github.com/laravelv/session/releases)

Session store for Laravel V (`import laravelv.session`). In-memory string
map with `put / get / has / forget / flush`; file/database/Redis drivers
build on this surface (see roadmap in `laravelv/laravel`).

## Install

```sh
mkdir -p .vmodules/laravelv
git clone https://github.com/laravelv/session .vmodules/laravelv/session
git -C .vmodules/laravelv/session checkout v0.5.0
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
