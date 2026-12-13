import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import {
    afterEach,
    beforeEach,
    test,
} from 'node:test';
import {
    existsSync,
    mkdirSync,
    mkdtempSync,
    readFileSync,
    rmSync,
    writeFileSync,
} from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptPath = fileURLToPath(new URL('./scaffold-userscript.mjs', import.meta.url));
let temporaryRoot;

beforeEach(() => {
    temporaryRoot = mkdtempSync(path.join(os.tmpdir(), 'userscript-scaffold-'));
});

afterEach(() => {
    rmSync(temporaryRoot, { recursive: true, force: true });
});

function runScaffold(cwd, args = []) {
    return spawnSync(process.execPath, [scriptPath, ...args], {
        cwd,
        encoding: 'utf8',
    });
}

test('initializes the current project root and merges existing metadata safely', () => {
    writeFileSync(path.join(temporaryRoot, 'package.json'), JSON.stringify({
        name: '@team/demo-app',
        description: 'Demo userscript',
        type: 'commonjs',
        scripts: { 'userscript:dev': 'node custom-dev.js' },
        dependencies: {},
    }, null, 2));
    writeFileSync(path.join(temporaryRoot, '.gitignore'), '.cache/\n');
    writeFileSync(path.join(temporaryRoot, 'README.md'), 'Project README\n');

    const result = runScaffold(temporaryRoot);

    assert.equal(result.status, 0, result.stderr);
    const config = readFileSync(path.join(temporaryRoot, 'project.config.mjs'), 'utf8');
    assert.match(config, /name: "Demo App"/);
    assert.match(config, /namespace: "local\.team-demo-app"/);
    assert.match(config, /description: "Demo userscript"/);
    assert.match(config, /output: "team-demo-app\.user\.js"/);
    assert.match(config, /https:\/\/example\.invalid\/\*/);

    const manifest = JSON.parse(readFileSync(path.join(temporaryRoot, 'package.json'), 'utf8'));
    assert.equal(manifest.type, 'commonjs');
    assert.equal(manifest.scripts['userscript:dev'], 'node custom-dev.js');
    assert.equal(manifest.scripts['userscript:dev:1'], 'node .dev/dev.mjs');
    assert.equal(manifest.scripts['userscript:build'], 'node .dev/build.mjs');
    assert.equal(manifest.devDependencies.vite, '^8.0.11');
    assert.equal(readFileSync(path.join(temporaryRoot, 'README.md'), 'utf8'), 'Project README\n');

    const gitignore = readFileSync(path.join(temporaryRoot, '.gitignore'), 'utf8');
    assert.match(gitignore, /^\.cache\/$/m);
    assert.match(gitignore, /^dist\/$/m);
    assert.match(gitignore, /^node_modules\/$/m);
    assert.doesNotMatch(gitignore, /^\.agents\/$/m);
    assert.doesNotMatch(gitignore, /^\.github\/copilot-instructions\.md$/m);
    assert.equal(existsSync(path.join(temporaryRoot, 'src/handlers/example.js')), false);
    assert.match(result.stdout, /npm run userscript:dev:1/);
});

test('initializes a specified directory that does not exist yet', () => {
    const target = path.join(temporaryRoot, 'new-project');
    const result = runScaffold(temporaryRoot, [target]);

    assert.equal(result.status, 0, result.stderr);
    const manifest = JSON.parse(readFileSync(path.join(target, 'package.json'), 'utf8'));
    assert.equal(manifest.name, 'new-project');
    assert.match(readFileSync(path.join(target, 'project.config.mjs'), 'utf8'), /name: "New Project"/);
    const readme = readFileSync(path.join(target, 'README.md'), 'utf8');
    assert.match(readme, /npm run userscript:dev/);
    assert.match(readme, /npm run userscript:build/);
    assert.doesNotMatch(readme, /__USERSCRIPT_/);
});

test('documents the actual script command when a package script name is occupied', () => {
    writeFileSync(path.join(temporaryRoot, 'package.json'), JSON.stringify({
        name: 'script-demo',
        scripts: { 'userscript:dev': 'node custom-dev.js' },
    }));

    const result = runScaffold(temporaryRoot);

    assert.equal(result.status, 0, result.stderr);
    const readme = readFileSync(path.join(temporaryRoot, 'README.md'), 'utf8');
    assert.match(readme, /npm run userscript:dev:1/);
    assert.doesNotMatch(readme, /__USERSCRIPT_/);
});

test('reports file conflicts before writing any scaffold files', () => {
    mkdirSync(path.join(temporaryRoot, 'src'), { recursive: true });
    writeFileSync(path.join(temporaryRoot, 'src/main.js'), 'existing entry\n');

    const result = runScaffold(temporaryRoot);

    assert.notEqual(result.status, 0);
    assert.match(result.stderr, /src[/\\]main\.js/);
    assert.equal(readFileSync(path.join(temporaryRoot, 'src/main.js'), 'utf8'), 'existing entry\n');
    assert.equal(existsSync(path.join(temporaryRoot, 'package.json')), false);
    assert.equal(existsSync(path.join(temporaryRoot, 'project.config.mjs')), false);
});
