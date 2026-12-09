module session

import crypto.rand
import encoding.base64

// Session is an explicit string-keyed session store. Transport (cookies,
// headers) is handled by `SessionCodec`, which signs and expires the
// payload; this value itself never leaves the process except through it.
pub struct Session {
mut:
	values map[string]string
pub mut:
	sid string
}

pub fn new_session() Session {
	return Session{
		values: map[string]string{}
		sid:    new_sid()
	}
}

// sid_of returns the session id, minting one when absent (e.g. sessions
// restored from older payloads).
pub fn (mut s Session) sid_of() string {
	if s.sid == '' {
		s.sid = new_sid()
	}
	return s.sid
}

// rotate_sid replaces the session id (fixation protection). Call on
// privilege change (login/logout) and re-issue the transport cookie.
pub fn (mut s Session) rotate_sid() {
	s.sid = new_sid()
}

fn new_sid() string {
	mut buf := []u8{len: 16}
	rand.read(mut buf) or { return '' }
	return base64.url_encode(buf)
}

pub fn (mut s Session) put(key string, value string) {
	s.values[key] = value
}

pub fn (s Session) get(key string) ?string {
	val := s.values[key] or { return none }
	return val
}

pub fn (mut s Session) forget(key string) {
	s.values.delete(key)
}

pub fn (s Session) has(key string) bool {
	return key in s.values
}

pub fn (s Session) all() map[string]string {
	return s.values.clone()
}

pub fn (mut s Session) flush() {
	s.values.clear()
}
