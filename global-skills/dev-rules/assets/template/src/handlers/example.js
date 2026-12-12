// 示例 handler：演示 manifest 契约、样式注入、ElementTracker 和清理函数。
// 写自己的站点逻辑时，复制本文件或在 src/handlers/ 下新增模块；
// 入口会自动收集所有导出 manifest 的模块，不需要改 src/main.js。
import ElementTracker from '../core/ElementTracker.js';

// 与 project.config.js 的 sites 对应；多个站点时，每个 handler 自己判断 hostname
const HOST = 'example.com';
const TARGET = '[data-example]';

// order 小者先初始化；只有一个 handler 时随便写
export const manifest = { order: 100, init };

function init() {
    if (location.hostname !== HOST) return;

    // 默认 @run-at document-idle，document.head 已存在；改成 document-start 时先等 DOM
    const style = document.createElement('style');
    style.textContent = `${TARGET} { outline: 2px dashed #ff9000; outline-offset: 2px; }`;
    document.head.append(style);

    // ElementTracker 是单例，站点异步插入的节点也能被跟踪；
    // 不要在这里调用 dispose()，重复注入时由 core/lifecycle.js 统一清理
    new ElementTracker().track(TARGET, (el) => {
        el.dataset.exampleTracked = '1';
    });

    // init() 返回清理函数；所有监听、节点、定时器都应在里释放
    return () => style.remove();
}
