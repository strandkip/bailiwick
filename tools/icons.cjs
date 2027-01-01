//
// Copyright (c) 2027 Joe Abley
//
// Permission to use, copy, modify, and distribute this software for any
// purpose with or without fee is hereby granted, provided that the above
// copyright notice and this permission notice appear in all copies.
//
// THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
// WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
// MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
// ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
// WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
// ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
// OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
//
// Where any part of this software is not protected by copyright, the
// author claims no rights in it, and anyone may use, copy, modify and
// distribute it for any purpose without restriction. The disclaimer
// above applies to it too.
//
// Makes static/favicon.ico and static/apple-touch-icon.png from the
// favicon.svg that tools/draw made. They are for browsers that do not
// take an SVG, and for a phone's home screen. Run by hand when badge() in
// tools/draw changes: `make && node tools/icons.cjs`. It needs
// Playwright and its Chromium, which nothing else here does.

const { readFileSync, writeFileSync } = require("node:fs");
const { join } = require("node:path");
const { chromium } = require("playwright");

const top = join(__dirname, "..");
const svg = readFileSync(join(top, "public/favicon.svg")).toString("base64");

async function png(browser, size, margin, background) {
	const page = await browser.newPage({
		viewport: { width: size, height: size },
	});
	await page.setContent(
		`<body style="margin:0;background:${background}">` +
			`<img style="display:block;margin:${margin}px" ` +
			`width="${size - 2 * margin}" height="${size - 2 * margin}" ` +
			`src="data:image/svg+xml;base64,${svg}">`,
	);
	const image = await page.screenshot({ omitBackground: true });
	await page.close();
	return image;
}

// An .ico is a directory of pictures, and then the pictures.
function ico(images) {
	const head = Buffer.alloc(6 + 16 * images.length);
	head.writeUInt16LE(1, 2);
	head.writeUInt16LE(images.length, 4);
	let offset = head.length;
	images.forEach(([size, data], i) => {
		const at = 6 + 16 * i;
		head.writeUInt8(size, at);
		head.writeUInt8(size, at + 1);
		head.writeUInt16LE(1, at + 4);
		head.writeUInt16LE(32, at + 6);
		head.writeUInt32LE(data.length, at + 8);
		head.writeUInt32LE(offset, at + 12);
		offset += data.length;
	});
	return Buffer.concat([head, ...images.map(([, data]) => data)]);
}

(async () => {
	const browser = await chromium.launch();
	const images = [];
	for (const size of [16, 32, 48])
		images.push([size, await png(browser, size, 0, "transparent")]);
	writeFileSync(join(top, "static/favicon.ico"), ico(images));
	writeFileSync(
		join(top, "static/apple-touch-icon.png"),
		await png(browser, 180, 16, "#f6f0e0"),
	);
	await browser.close();
})();
