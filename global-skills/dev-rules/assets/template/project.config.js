// 脚本元数据：构建插件从这里读取，改完不需要碰 .dev/。
// version 由 .dev/version.txt 自动维护，不要手写在这里。
const config = {
    name: 'My Userscript',
    namespace: 'https://github.com/your-name/',
    description: '在这里写脚本用途',
    output: 'my-userscript.user.js',
    // @match 的唯一来源，写法与 @match 一致；新增站点直接加一行
    sites: [
        'https://example.com/*',
    ],
    // 'none' 表示直接跑在页面上下文，不能用 GM_*；
    // 需要时换成数组，例如 ['GM_setValue', 'GM_xmlhttpRequest']，插件会扫描产物补齐
    grant: 'none',
    // 注入时机：document-start / document-end / document-idle
    runAt: 'document-idle',
};

export default config;
