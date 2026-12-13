import project from '../project.config.mjs';
import { disposeAll, registerCleanup } from './core/lifecycle.js';

// handler 入口自动收集：新增站点只要在 src/handlers/ 下放一个导出 manifest 的模块，
// 不用改这里。manifest = { order, init }，order 小者先初始化。
const HANDLER_MODULES = import.meta.glob(
    ['./handlers/*.js', './handlers/*/index.js'],
    { eager: true },
);

// 同一页面上可能同时装着本脚本与别的脚本：清理键用产物文件名做命名空间，
// 否则两者会互相拆掉对方的观察器和监听器。
const TEARDOWN_KEY = `__${project.output}_teardown__`;

const manifests = Object.values(HANDLER_MODULES)
    .map(module => module.manifest)
    .filter(Boolean)
    .sort((a, b) => a.order - b.order);

// 每个 handler 自己判断 location.hostname；入口只负责统一初始化和清理。
// 单个 handler 失败不应该拖住其它站点，捕获后继续初始化下一个。
function initialize() {
    for (const { init } of manifests) {
        try {
            registerCleanup(init());
        } catch (error) {
            console.error(`[${project.name}] handler 初始化失败`, error);
        }
    }
}

// 脚本管理器重新执行同一份脚本时，先拆掉上一轮的观察器、监听器和注入节点，
// 否则重复注入会叠加出多份实例。@grant none 下脚本就在页面上下文，直接挂 window。
if (typeof window[TEARDOWN_KEY] === 'function') window[TEARDOWN_KEY]();
// 先挂上清理函数再初始化：即使初始化中途失败，下一轮仍能清理掉已经登记的资源。
window[TEARDOWN_KEY] = disposeAll;
initialize();
