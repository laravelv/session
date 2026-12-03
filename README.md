# laravel-v/session

Session store for Laravel V (`import session`). In-memory string map with
`put / get / has / forget / flush`; file/database/Redis drivers build on
this surface (see roadmap in `laravel-v/laravel`).

## Install

```sh
mkdir -p .vmodules
git clone https://github.com/laravel-v/session .vmodules/session
git -C .vmodules/session checkout v0.1.0
```

## Use

```v
import session

mut s := session.new_session()
s.put('user', 'alice')
user := s.get('user') or { 'guest' }
```
