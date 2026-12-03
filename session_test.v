module session

fn test_session_lifecycle() {
	mut s := new_session()
	s.put('user', 'alice')
	assert (s.get('user') or { '' }) == 'alice'
	assert s.has('user')
	assert s.all()['user'] == 'alice'
	s.forget('user')
	assert !s.has('user')
	s.put('a', 'b')
	s.flush()
	assert !s.has('a')
}
