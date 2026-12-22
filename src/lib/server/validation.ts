// Checks shared by the contribute form and the search-claim form.

export function validateUsername(username: string) {
	if (username.length < 2 || username.length > 32) {
		return 'Use a username between 2 and 32 characters.';
	}
	if (!/^[\p{L}\p{N}_. -]+$/u.test(username)) {
		return 'The username contains unsupported characters.';
	}
	return null;
}

export function validateHttpUrl(value: string) {
	if (!value) return null;
	try {
		const parsedUrl = new URL(value);
		if (parsedUrl.protocol !== 'http:' && parsedUrl.protocol !== 'https:') {
			return 'Use a valid http or https link.';
		}
	} catch {
		return 'Use a valid http or https link.';
	}
	return null;
}
