// Email to the site owner whenever something changes: a research page is
// created, edited, published or restored, a file is attached or removed, an
// open problem is submitted, or results are added to the archive.
//
// The message goes through Cloudflare's `send_email` binding (NOTIFY_EMAIL).
// The recipient is the secret NOTIFY_TO and is never in the repository or in
// any response; the sender is the variable NOTIFY_FROM, an address on a domain
// with Email Routing. Without all three nothing is sent. Sending happens after
// the response, and a failure is only logged, so it can never break a request.

type Notice = {
	// What happened, for the subject line.
	subject: string;
	// Who did it, as shown on the site.
	by: string;
	// Path of the page concerned, such as /research/sixth-powers/.
	path?: string;
	// Extra lines, such as the edit comment.
	details?: (string | null | undefined)[];
};

type NotifyEvent = { platform?: App.Platform; url: URL };

function base64(text: string): string {
	let binary = '';
	for (const byte of new TextEncoder().encode(text)) binary += String.fromCharCode(byte);
	return btoa(binary);
}

// Header values are single-line; anything outside ASCII is encoded (RFC 2047).
function header(value: string): string {
	const line = value.replace(/[\r\n]+/g, ' ').slice(0, 200);
	return /^[\x20-\x7e]*$/.test(line) ? line : `=?UTF-8?B?${base64(line)}?=`;
}

export function buildMessage(from: string, to: string, subject: string, body: string): string {
	const domain = from.split('@')[1] ?? 'localhost';
	return [
		`From: Equal Sums of Powers <${from}>`,
		`To: <${to}>`,
		`Subject: ${header(subject)}`,
		`Message-ID: <${crypto.randomUUID()}@${domain}>`,
		`Date: ${new Date().toUTCString().replace('GMT', '+0000')}`,
		'MIME-Version: 1.0',
		'Content-Type: text/plain; charset=utf-8',
		'Content-Transfer-Encoding: base64',
		'',
		base64(body).replace(/(.{76})/g, '$1\r\n')
	].join('\r\n');
}

async function send(env: App.Platform['env'], subject: string, body: string): Promise<void> {
	const { NOTIFY_EMAIL: binding, NOTIFY_TO: to, NOTIFY_FROM: from } = env;
	if (!binding || !to || !from) return;
	// Only exists in the Workers runtime.
	const { EmailMessage } = await import('cloudflare:email');
	await binding.send(new EmailMessage(from, to, buildMessage(from, to, subject, body)));
}

export function notify(event: NotifyEvent, notice: Notice): void {
	const platform = event.platform;
	if (!platform?.env) return;
	const body = [
		notice.subject,
		`By: ${notice.by}`,
		...(notice.details ?? []).filter((line): line is string => Boolean(line?.trim())),
		notice.path ? `\n${event.url.origin}${notice.path}` : null
	]
		.filter((line) => line !== null)
		.join('\n');
	const work = send(platform.env, `[powersums] ${notice.subject}`, body).catch((cause) => {
		console.error('notification email failed:', cause instanceof Error ? cause.message : cause);
	});
	platform.ctx?.waitUntil(work);
}
