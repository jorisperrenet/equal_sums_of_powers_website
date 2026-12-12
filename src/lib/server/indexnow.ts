// Tells search engines that take part in IndexNow (Bing, Yandex, Seznam and
// others; not Google) that pages changed, so they are fetched again soon.
// The key is public by design: it is served at /<key>.txt to prove that the
// request comes from this site. Only the production host sends anything.

const HOST = 'powersums.jorisperrenet.com';
const KEY = '32f4b929b80973ab257466afff66331e';

type IndexNowEvent = { platform?: App.Platform; url: URL };

export function indexNow(event: IndexNowEvent, paths: string[]): void {
	if (event.url.hostname !== HOST || !paths.length) return;
	const work = fetch('https://api.indexnow.org/indexnow', {
		method: 'POST',
		headers: { 'content-type': 'application/json; charset=utf-8' },
		body: JSON.stringify({
			host: HOST,
			key: KEY,
			keyLocation: `https://${HOST}/${KEY}.txt`,
			urlList: paths.map((path) => `https://${HOST}${path}`)
		})
	})
		.then((response) => {
			if (!response.ok) console.error('IndexNow answered', response.status);
		})
		.catch((cause) => {
			console.error('IndexNow failed:', cause instanceof Error ? cause.message : cause);
		});
	event.platform?.ctx?.waitUntil(work);
}
