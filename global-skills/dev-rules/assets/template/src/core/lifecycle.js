// 运行时生命周期：handler 的清理回调与 core 模块的全局清理都登记在这里，
// 入口只调 disposeAll()，不认识具体模块。
//
// 注意：disposeAll 是按「本轮脚本执行」的闭包工作的。脚本被重新注入时，
// 上一轮的 disposeAll 只清理上一轮的登记项，不会误伤新实例。
import project from '../../project.config.mjs';
import ElementTracker from './ElementTracker.js';

const cleanups = [];

// handler 的 init() 返回的函数走这里；非函数直接忽略
export function registerCleanup(cleanup) {
    if (typeof cleanup === 'function') cleanups.push(cleanup);
}

// 逆序执行（后注册先清理），单个失败不影响其余；最后清 core 单例
export function disposeAll() {
    for (const cleanup of cleanups.splice(0).reverse()) {
        try {
            cleanup();
        } catch (error) {
            console.warn(`[${project.name}] 清理失败`, error);
        }
    }
    ElementTracker.disposeInstance();
}
