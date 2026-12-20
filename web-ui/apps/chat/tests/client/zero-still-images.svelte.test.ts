import { ZERO_UI } from '#lib/constants/app.constants.ts';
import { parseFilesToMessageExtras, processFilesToChatUploaded } from '#lib/utils/browser-only.ts';
import { capImageDataUrlSize } from '#lib/utils/cap-img-size.ts';
import { filterFilesByModalities } from '#lib/utils/modality-file-validation.ts';
import { describe, expect, it } from 'vitest';

const caps = { hasAudio: false, hasVideo: false, hasVision: true };

describe.runIf(ZERO_UI)('Zero still images', () => {
	for (const [extension, mime, encoded] of [
		[
			'webp',
			'image/webp',
			'UklGRooAAABXRUJQVlA4WAoAAAACAAAAAQAAAAAAQU5JTQYAAAAAAAAAAABBTk1GLAAAAAAAAAAAAAEAAAAAAGQAAAJWUDhMFAAAAC8BAAAAD3AKjyt41GP+g0MFIvofQU5NRioAAAAAAAAAAAABAAAAAABkAAAAVlA4TBEAAAAvAQAAAAdQlMrUo/+BiOh/AAA='
		],
		[
			'gif',
			'image/gif',
			'R0lGODlhAgABAIAAAP8AAAAA/yH5BAQyAAAALAAAAAACAAEAAAICRAoAIfkEBDIAAAAsAQAAAAEAAQAAAgJEAQA7'
		],
		['qoi', 'image/qoi', 'cW9pZgAAAAIAAAABAwD/yGQyAP/IZDKAAAAAAAAAAAE='],
		['thumbhash', 'image/x-thumbhash', 'w77+3OcRJYB4d3h/iIeHeEh3eIhw+j3A']
	]) {
		it(`keeps original .${extension} bytes through upload, saved message and send`, async () => {
			const file = new File(
				[Uint8Array.from(atob(encoded), (c) => c.charCodeAt(0))],
				'example.' + extension,
				{ type: ['gif', 'webp'].includes(extension) ? mime : '' }
			);
			const { supportedFiles } = filterFilesByModalities([file], caps);
			const uploaded = await processFilesToChatUploaded(supportedFiles);
			const { extras } = await parseFilesToMessageExtras(uploaded);
			const saved = JSON.parse(JSON.stringify(extras));
			expect(saved).toHaveLength(1);
			const original = 'data:' + mime + ';base64,' + encoded;
			expect(saved[0].base64Url).toBe(original);
			expect(await capImageDataUrlSize(saved[0].base64Url, 0.000001)).toBe(original);
		});
	}
	it('requires vision for extension-only uploads and rejects conflicting image labels', () => {
		const file = new File(['x'], 'image.PKM');
		expect(
			filterFilesByModalities([file], { ...caps, hasVision: false }).supportedFiles
		).toHaveLength(0);
		const mislabeled = new File(['x'], 'image.gif', { type: 'image/png' });
		expect(filterFilesByModalities([mislabeled], caps).supportedFiles).toHaveLength(0);
	});
});
