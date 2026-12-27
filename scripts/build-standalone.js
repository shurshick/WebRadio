const fs = require('node:fs');
const path = require('node:path');

const root = path.join(__dirname, '..');
const read = file => fs.readFileSync(path.join(root, file), 'utf8');

function buildStandalone() {
    let html = read('index.html').replace(/\r\n/g, '\n');
    function replaceOnce(oldText, newText) {
        if (html.split(oldText).length !== 2) throw new Error(`Expected one occurrence: ${oldText.slice(0, 80)}`);
        html = html.replace(oldText, newText);
    }

    for (const font of ['inter-latin', 'inter-cyrillic', 'fa-solid']) {
        const file = 'vendor/' + font + '.woff2';
        replaceOnce(file, 'data:font/woff2;base64,' + fs.readFileSync(path.join(root, file)).toString('base64'));
    }
    replaceOnce('<link rel="stylesheet" href="horizon.css">', '<style>\n' + read('horizon.css') + '\n</style>');
    const licenses = ['Inter-OFL.txt', 'FontAwesome-LICENSE.txt'].map(file => read('vendor/' + file));
    replaceOnce('</head>', '<!--\n' + licenses.join('\n') + '\n-->\n</head>');
    const hls = read('vendor/hls.min.js');
    const core = read('js/sonara-core.js');
    if (/<\/script/i.test(hls) || /<\/script/i.test(core)) throw new Error('Inline script terminator in dependency');
    replaceOnce(
        '<script src="vendor/hls.min.js"></script>',
        `<script>\n${hls}\n</script>`
    );
    replaceOnce('<script src="js/sonara-core.js"></script>', `<script>\n${core}\n</script>`);
    replaceOnce('    <link rel="manifest" href="manifest.json">\n', '');
    replaceOnce(`        if ('serviceWorker' in navigator) {
            window.addEventListener('load', () => {
                navigator.serviceWorker.register('sw.js').catch(err => console.log('SW ref failed', err));
            });
        }
`, '');
    const installer = fs.readFileSync(path.join(root, 'install-shutdown.bat')).toString('base64');
    replaceOnce("a.href = 'install-shutdown.bat';", `a.href = 'data:application/octet-stream;base64,${installer}';`);
    return html;
}

if (require.main === module) {
    const output = process.argv[2];
    if (!output) throw new Error('Usage: node scripts/build-standalone.js <output-path>');
    fs.mkdirSync(path.dirname(path.resolve(output)), { recursive: true });
    fs.writeFileSync(output, buildStandalone());
    console.log(path.resolve(output));
}

module.exports = buildStandalone;
