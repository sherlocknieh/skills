// 脚本元数据：构建插件从这里读取，改完不需要碰 .dev/。
// version 由 .dev/version.txt 自动维护，不要手写在这里。
const config = {
    name: '__USERSCRIPT_NAME__',
    namespace: '__USERSCRIPT_NAMESPACE__',
    description: '__USERSCRIPT_DESCRIPTION__',
    output: '__USERSCRIPT_OUTPUT__',
    // @match 的唯一来源，写法与 @match 一致；新增站点直接加一行
    sites: [
        'https://example.invalid/*',
    ],
    // 'none' 表示直接跑在页面上下文，不能用 GM_*；
    // 需要时换成数组，例如 ['GM_setValue', 'GM_xmlhttpRequest']，插件会扫描产物补齐
    grant: 'none',
    // 注入时机：document-start / document-end / document-idle
    runAt: 'document-idle',
};

export default config;
