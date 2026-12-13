import {
    copyFileSync,
    existsSync,
    lstatSync,
    mkdirSync,
    readFileSync,
    readdirSync,
    realpathSync,
    statSync,
    writeFileSync,
} from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const skillDirectory = path.resolve(fileURLToPath(new URL('..', import.meta.url)));
const templateDirectory = path.join(skillDirectory, 'assets', 'template');
const gitRootResult = spawnSync(
    'git',
    ['-C', process.cwd(), 'rev-parse', '--show-toplevel'],
    { encoding: 'utf8' },
);
const defaultTarget = gitRootResult.status === 0
    ? gitRootResult.stdout.trim()
    : process.cwd();
const targetArgument = process.argv[2] ?? defaultTarget;
const requestedTarget = path.resolve(targetArgument);
const targetDirectory = existsSync(requestedTarget)
    ? realpathSync(requestedTarget)
    : requestedTarget;
function isWithin(parent, child) {
    const relativePath = path.relative(parent, child);
    return relativePath === ''
        || (!relativePath.startsWith(`..${path.sep}`)
            && relativePath !== '..'
            && !path.isAbsolute(relativePath));
}

if (isWithin(skillDirectory, targetDirectory) || isWithin(targetDirectory, skillDirectory)) {
    throw new Error('目标目录不能位于 skill 源仓库内，也不能是其上级目录。');
}

if (existsSync(targetDirectory) && !statSync(targetDirectory).isDirectory()) {
    throw new Error(`目标路径不是目录: ${targetDirectory}`);
}

function listFiles(directory, relativeDirectory = '') {
    return readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
        const relativePath = path.join(relativeDirectory, entry.name);
        const absolutePath = path.join(directory, entry.name);
        return entry.isDirectory()
            ? listFiles(absolutePath, relativePath)
            : [relativePath];
    });
}

function toSlug(value) {
    return String(value)
        .normalize('NFKD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '-')
        .replace(/^-+|-+$/g, '') || 'userscript';
}

function toDisplayName(value) {
    const parts = String(value).replace(/^@[^/]+\//, '').split(/[-_.\s/]+/).filter(Boolean);
    return parts
        .map(part => `${part[0].toUpperCase()}${part.slice(1)}`)
        .join(' ') || 'Userscript';
}

function parsePackageManifest(filePath) {
    const content = readFileSync(filePath, 'utf8');
    let manifest;
    try {
        manifest = JSON.parse(content);
    } catch (error) {
        throw new Error(`无法解析 ${filePath}: ${error.message}`);
    }
    if (!manifest || typeof manifest !== 'object' || Array.isArray(manifest)) {
        throw new Error(`${filePath} 必须是 JSON 对象。`);
    }
    return manifest;
}

function setTemplateValue(source, marker, value) {
    const token = `'${marker}'`;
    if (source.split(token).length !== 2) {
        throw new Error(`模板配置中必须且只能有一个 ${marker}。`);
    }
    return source.replace(token, JSON.stringify(value));
}

function mergeGitignore(existing, template) {
    const existingLines = existing.split(/\r?\n/);
    const knownLines = new Set(existingLines);
    const additions = template
        .split(/\r?\n/)
        .filter(line => line.trim() && !knownLines.has(line));
    if (additions.length === 0) return existing;

    const newline = existing.includes('\r\n') ? '\r\n' : '\n';
    const separator = existing.length === 0 || existing.endsWith('\n') ? '' : newline;
    const prefix = existing.length === 0 ? '' : newline;
    return `${existing}${separator}${prefix}${additions.join(newline)}${newline}`;
}

function chooseScriptName(scripts, preferredName, command) {
    let scriptName = preferredName;
    let suffix = 1;
    while (Object.hasOwn(scripts, scriptName) && scripts[scriptName] !== command) {
        scriptName = `${preferredName}:${suffix}`;
        suffix += 1;
    }
    scripts[scriptName] = command;
    return scriptName;
}

const packagePath = path.join(targetDirectory, 'package.json');
const hasPackageManifest = existsSync(packagePath);
if (hasPackageManifest && (!lstatSync(packagePath).isFile())) {
    throw new Error('package.json 必须是普通文件，不会覆盖目录或符号链接。');
}
const existingPackage = hasPackageManifest ? parsePackageManifest(packagePath) : null;
const projectLabel = typeof existingPackage?.name === 'string' && existingPackage.name
    ? existingPackage.name
    : path.basename(targetDirectory);
const scriptName = toDisplayName(projectLabel);
const scriptSlug = toSlug(projectLabel);
const scriptDescription = (typeof existingPackage?.description === 'string'
    ? existingPackage.description.trim()
    : '')
    || `油猴脚本：${scriptName}`;
const templateManifest = parsePackageManifest(path.join(templateDirectory, 'package.json'));
const packageManifest = existingPackage ?? templateManifest;

if (packageManifest.scripts != null && (typeof packageManifest.scripts !== 'object'
    || Array.isArray(packageManifest.scripts))) {
    throw new Error('package.json 的 scripts 必须是对象。');
}
if (!packageManifest.scripts) {
    packageManifest.scripts = {};
}
const devCommand = chooseScriptName(packageManifest.scripts, 'userscript:dev', 'node .dev/dev.mjs');
const buildCommand = chooseScriptName(packageManifest.scripts, 'userscript:build', 'node .dev/build.mjs');

if (hasPackageManifest) {
    if (packageManifest.devDependencies != null
        && (typeof packageManifest.devDependencies !== 'object'
            || Array.isArray(packageManifest.devDependencies))) {
        throw new Error('package.json 的 devDependencies 必须是对象。');
    }
    if (!packageManifest.devDependencies) {
        packageManifest.devDependencies = {};
    }
    const dependencies = packageManifest.dependencies;
    if (dependencies != null
        && (typeof dependencies !== 'object' || Array.isArray(dependencies))) {
        throw new Error('package.json 的 dependencies 必须是对象。');
    }
    if (!dependencies?.vite && !packageManifest.devDependencies.vite) {
        packageManifest.devDependencies.vite = templateManifest.devDependencies.vite;
    }
} else {
    packageManifest.name = scriptSlug;
    packageManifest.description = `${scriptName} 油猴脚本开发框架`;
}

const configTemplatePath = path.join(templateDirectory, 'project.config.mjs');
let configContent = readFileSync(configTemplatePath, 'utf8');
for (const [marker, value] of [
    ['__USERSCRIPT_NAME__', scriptName],
    ['__USERSCRIPT_NAMESPACE__', `local.${scriptSlug}`],
    ['__USERSCRIPT_DESCRIPTION__', scriptDescription],
    ['__USERSCRIPT_OUTPUT__', `${scriptSlug}.user.js`],
]) {
    configContent = setTemplateValue(configContent, marker, value);
}

const templateFiles = listFiles(templateDirectory);
const mergeableFiles = new Set(['README.md', '.gitignore', 'package.json']);
const conflictingFiles = templateFiles.filter((relativePath) => {
    if (mergeableFiles.has(relativePath)) return false;
    return existsSync(path.join(targetDirectory, relativePath));
});

if (conflictingFiles.length > 0) {
    throw new Error([
        `以下文件已存在，未写入任何文件:`,
        ...conflictingFiles.map(file => `  - ${file}`),
        '请先处理冲突后重试。',
    ].join('\n'));
}

const readmePath = path.join(targetDirectory, 'README.md');
const readmeWasPresent = existsSync(readmePath);
if (readmeWasPresent && !lstatSync(readmePath).isFile()) {
    throw new Error('README.md 必须是普通文件，不会覆盖目录或符号链接。');
}
const gitignorePath = path.join(targetDirectory, '.gitignore');
const gitignoreWasPresent = existsSync(gitignorePath);
if (gitignoreWasPresent && !lstatSync(gitignorePath).isFile()) {
    throw new Error('.gitignore 必须是普通文件，不会覆盖目录或符号链接。');
}
const templateGitignore = readFileSync(path.join(templateDirectory, '.gitignore'), 'utf8');
const mergedGitignore = gitignoreWasPresent
    ? mergeGitignore(readFileSync(gitignorePath, 'utf8'), templateGitignore)
    : templateGitignore;
const readmeContent = readFileSync(path.join(templateDirectory, 'README.md'), 'utf8')
    .replaceAll('__USERSCRIPT_DEV_SCRIPT__', devCommand)
    .replaceAll('__USERSCRIPT_BUILD_SCRIPT__', buildCommand);

mkdirSync(targetDirectory, { recursive: true });

for (const relativePath of templateFiles) {
    if (relativePath === 'package.json' || relativePath === '.gitignore') continue;
    if (relativePath === 'README.md' && existsSync(path.join(targetDirectory, 'README.md'))) continue;

    const sourcePath = path.join(templateDirectory, relativePath);
    const destinationPath = path.join(targetDirectory, relativePath);
    mkdirSync(path.dirname(destinationPath), { recursive: true });

    if (relativePath === 'project.config.mjs') {
        writeFileSync(destinationPath, configContent);
    } else if (relativePath === 'README.md') {
        writeFileSync(destinationPath, readmeContent);
    } else {
        copyFileSync(sourcePath, destinationPath);
    }
}

const targetPackageContent = `${JSON.stringify(packageManifest, null, 4)}\n`;
writeFileSync(packagePath, targetPackageContent);

if (!gitignoreWasPresent || mergedGitignore !== readFileSync(gitignorePath, 'utf8')) {
    writeFileSync(gitignorePath, mergedGitignore);
}

mkdirSync(path.join(targetDirectory, 'src', 'handlers'), { recursive: true });

console.log(`油猴脚本框架已初始化到: ${targetDirectory}`);
console.log(`脚本信息: ${scriptName} / ${scriptDescription}`);
console.log('站点匹配使用 https://example.invalid/* 安全占位值，请替换后再用于真实站点。');
console.log(`运行: npm run ${devCommand}`);
console.log(`构建: npm run ${buildCommand}`);
if (readmeWasPresent) console.log('已有 README.md 已保留，模板说明未覆盖。');
