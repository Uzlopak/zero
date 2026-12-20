import { ZERO_UI } from '#lib/constants/app.constants.ts';

// Mirrors the upload labels in src/qwen-vl/image_format.cpp. The server checks
// the label against the bytes, including when a projection is already cached.
const formats = [
	[['png'], ['image/png']],
	[['jpg', 'jpeg', 'jpe'], ['image/jpeg']],
	[['gif'], ['image/gif']],
	[['webp'], ['image/webp']],
	[['bmp'], ['image/bmp', 'image/x-ms-bmp']],
	[['tga'], ['image/x-tga', 'image/x-targa']],
	[['pgm'], ['image/x-portable-graymap', 'image/x-portable-anymap']],
	[['ppm'], ['image/x-portable-pixmap', 'image/x-portable-anymap']],
	[['pnm'], ['image/x-portable-anymap', 'image/x-portable-graymap', 'image/x-portable-pixmap']],
	[['qoi'], ['image/qoi', 'image/x-qoi']],
	[['wbmp'], ['image/vnd.wap.wbmp']],
	[['pkm'], ['image/x-pkm']],
	[['handsum'], ['image/x-handsum']],
	[['nie'], ['image/x-nie']],
	[['thumbhash'], ['image/x-thumbhash']]
];

export function zeroImageType(type: string): boolean {
	return ZERO_UI && formats.some(([, types]) => types.includes(type));
}

function imageLabels(name: string) {
	const extension = name.match(/\.([^.]+)$/)?.[1]?.toLowerCase();
	return ZERO_UI && extension ? formats.find(([ext]) => ext.includes(extension))?.[1] : undefined;
}

export function zeroImageMime(name: string) {
	return imageLabels(name)?.[0];
}

export function labelZeroUpload(file: File): File | null {
	const labels = imageLabels(file.name);
	if (!labels) return file;
	if (file.type && file.type !== 'application/octet-stream')
		return labels.includes(file.type) ? file : null;
	return new File([file], file.name, { type: labels[0], lastModified: file.lastModified });
}
