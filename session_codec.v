module session

import crypto.hmac
import crypto.rand
import crypto.sha256
import encoding.base64
import net.http
import time
import x.json2

// SessionCodec is the signed cookie transport for `Session`.
//
// A cookie value is `v1.<payload>.<sig>` where payload is
// base64url(JSON `{sid, data, exp}`) and `sig =
// HMAC-SHA256(secret, "v1.<payload>")`. Verification is constant-time,
// expiry is enforced, and unknown/missing secrets fail closed.
//
// Fixation protection: `issue` mints a fresh `sid`; call it (and send the
// new cookie) on every privilege change — login, logout, privilege
// escalation. The application sends the cookie itself so flags stay
// explicit:
//
// ```v
// cookie := laravel.session_set_cookie(codec_value, secure: true)
#ctx.set_cookie(cookie)
#```

//
// Keep session data small (cookies cap around 4KB): identifiers and
// preferences here, rows in the database. Cookie theft is mitigated by
// `Secure`, `HttpOnly`, `SameSite=Lax`, short TTLs, and sid rotation —
// see SECURITY.md.
pub struct SessionCodec {
pub:
	secret      string
	cookie_name string = 'laravelv_session'
	ttl_seconds int    = 7200
}

// new_session_codec creates a transport codec. Empty secrets fail closed
// (`issue` returns '', `restore` returns none); production must pass a
// persistent high-entropy secret shared by every instance.
pub fn new_session_codec(secret string, ttl_seconds int) SessionCodec {
	mut ttl := ttl_seconds
	if ttl == 0 {
		ttl = 7200
	}
	return SessionCodec{
		secret:      secret
		ttl_seconds: ttl
	}
}

// has_secret reports whether the codec can operate.
pub fn (c SessionCodec) has_secret() bool {
	return c.secret != ''
}

// issue signs `session` into a cookie value, minting a fresh sid first
// (call on login/logout for fixation protection). Returns '' when the
// CSPRNG fails or no secret is configured.
pub fn (c SessionCodec) issue(mut session Session) string {
	if c.secret == '' {
		return ''
	}
	session.rotate_sid()
	return c.reissue(session)
}

// reissue signs the current session WITHOUT rotating the sid (normal
// response cycle after data changed). Prefer `issue` on privilege change.
pub fn (c SessionCodec) reissue(session Session) string {
	if c.secret == '' {
		return ''
	}
	inner := json2.encode(session.values.clone(), json2.EncoderOptions{})
	outer := json2.encode({
		'sid':  session.sid
		'exp':  (time.now().unix() + c.ttl_seconds).str()
		'data': inner
	}, json2.EncoderOptions{})
	raw := base64.url_encode_str(outer)
	mac := hmac.new(c.secret.bytes(), 'v1.${raw}'.bytes(), sha256.sum, sha256.block_size)
	return 'v1.${raw}.${base64.url_encode(mac)}'
}

// restore verifies a cookie value and rebuilds the session (data + sid).
// Any failure — shape, signature, expiry, empty sid — returns none without
// distinguishing the cause.
pub fn (c SessionCodec) restore(cookie_value string) ?Session {
	if c.secret == '' {
		return none
	}
	parts := cookie_value.split('.')
	if parts.len != 3 || parts[0] != 'v1' {
		return none
	}
	raw := parts[1]
	sig := base64.url_decode(parts[2])
	if raw == '' || sig.len == 0 {
		return none
	}
	expected := hmac.new(c.secret.bytes(), 'v1.${raw}'.bytes(), sha256.sum,
		sha256.block_size)
	if !hmac.equal(sig, expected) {
		return none
	}
	decoded := base64.url_decode_str(raw)
	outer := json2.decode[map[string]string](decoded, json2.DecoderOptions{}) or {
		return none
	}
	sid := outer['sid'] or { '' }
	exp := (outer['exp'] or { '' }).i64()
	inner := outer['data'] or { '' }
	if sid == '' {
		return none
	}
	if exp <= 0 || time.now().unix() > exp {
		return none
	}
	data := json2.decode[map[string]string](inner, json2.DecoderOptions{}) or {
		return none
	}
	mut s := new_session()
	s.sid = sid
	s.values = data.clone()
	return s
}

// session_cookie builds the `Set-Cookie` value the app hands to
// `ctx.set_cookie`. `secure` must be true in production (HTTPS); `path`
// defaults to `/`. Call `clear_session_cookie` on logout.
pub fn session_cookie(value string, secure bool) http.Cookie {
	return http.Cookie{
		name:      'laravelv_session'
		value:     value
		path:      '/'
		max_age:   7200
		secure:    secure
		http_only: true
		same_site: .same_site_lax_mode
	}
}

// clear_session_cookie expires the session cookie immediately.
pub fn clear_session_cookie() http.Cookie {
	return http.Cookie{
		name:      'laravelv_session'
		value:     ''
		path:      '/'
		max_age:   -1
		secure:    true
		http_only: true
		same_site: .same_site_lax_mode
	}
}

// random_session_nonce is a helper for brute-force-resistant per-request
// nonces (e.g. OAuth `state`) — 32 crypto-random bytes, base64url.
pub fn random_session_nonce() string {
	mut buf := []u8{len: 32}
	rand.read(mut buf) or { return '' }
	return base64.url_encode(buf)
}
