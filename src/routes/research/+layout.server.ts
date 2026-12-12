import type { LayoutServerLoad } from './$types';
import { currentEditor } from '$lib/server/research';

export const load: LayoutServerLoad = async ({ platform, cookies }) => {
	return { editor: await currentEditor(platform?.env.DB, cookies) };
};
