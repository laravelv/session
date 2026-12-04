# laravelv/session

Session store for Laravel V (`import laravelv.session`). In-memory string
map with `put / get / has / forget / flush`; file/database/Redis drivers
build on this surface (see roadmap in `laravelv/laravel`).

## Install

```sh
mkdir -p .vmodules/laravelv
git clone https://github.com/laravelv/session .vmodules/laravelv/session
git -C .vmodules/laravelv/session checkout v0.1.0
```

## Use

```v
import laravelv.session

mut s := session.new_session()
s.put('user', 'alice')
user := s.get('user') or { 'guest' }
```
