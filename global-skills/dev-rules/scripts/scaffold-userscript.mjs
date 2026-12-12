import { cpSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const targetArgument = process.argv[2];
if (!targetArgument) {
    throw new Error('用法: node scripts/scaffold.mjs <new-project-directory>');
}

const skillDirectory = path.resolve(fileURLToPath(new URL('..', import.meta.url)));
const templateDirectory = path.join(skillDirectory, 'assets', 'template');
const targetDirectory = path.resolve(targetArgument);
const relativeTarget = path.relative(skillDirectory, targetDirectory);
const targetIsInsideSkill = relativeTarget === ''
    || (!relativeTarget.startsWith(`..${path.sep}`)
        && relativeTarget !== '..'
        && !path.isAbsolute(relativeTarget));

if (targetIsInsideSkill) {
    throw new Error('目标目录不能位于 skill 自身目录内。');
}

if (existsSync(targetDirectory)) {
    throw new Error(`目标目录已存在，不会覆盖现有内容: ${targetDirectory}`);
}

cpSync(templateDirectory, targetDirectory, { recursive: true, errorOnExist: true, force: false });
console.log(`模板已复制到: ${targetDirectory}`);
