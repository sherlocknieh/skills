import os
import subprocess

from gi.repository import GObject, Nautilus

# Nautilus 文件夹右键菜单：由本扩展统一提供「用 VSCode 打开」「用 OpenCode 打开」
# 「分析磁盘占用」三项。nautilus-python 只按扩展文件的加载顺序排列不同 provider
# 的菜单项，无法在扩展内部指定先后，因此三项合并到同一个 MenuProvider，
# 菜单顺序就等于下方 ITEMS 元组的顺序。改顺序只需调整 ITEMS 中各行位置。

# 打开 Web UI 的共享启动脚本（按目录建会话并打开浏览器），与 DING 桌面右键复用同一份逻辑
LAUNCHER = os.path.expanduser('~/.local/bin/opencode-webui')


# 为每个不同目录各执行一次，避免多选同一目录时重复开窗
def _paths(files):
    seen = set()
    for f in files:
        path = f.get_location().get_path()
        if path and path not in seen:
            seen.add(path)
            yield path


def _open_vscode(_menu, files):
    for path in _paths(files):
        subprocess.Popen(["code", path])


def _open_opencode(_menu, files):
    for path in _paths(files):
        subprocess.Popen([LAUNCHER, path], cwd=path, start_new_session=True)


def _open_baobab(_menu, files):
    for path in _paths(files):
        subprocess.Popen(["baobab", path])


class CustomFolderMenuExtension(GObject.GObject, Nautilus.MenuProvider):
    # (唯一名后缀, 显示文字, 提示, 回调)；顺序即右键菜单中的显示顺序
    ITEMS = (
        ("baobab", "分析磁盘占用", "用磁盘占用分析器分析此文件夹", _open_baobab),
        ("vscode", "用 VSCode 打开", "在 Visual Studio Code 中打开", _open_vscode),
        ("opencode", "用 OpenCode 打开", "在 OpenCode Web UI 中打开", _open_opencode),
    )

    def _build(self, suffix, files):
        items = []
        for key, label, tip, handler in self.ITEMS:
            item = Nautilus.MenuItem(
                name="CustomFolderMenuExtension::%s_%s" % (key, suffix),
                label=label,
                tip=tip,
            )
            item.connect("activate", handler, files)
            items.append(item)
        return items

    # 仅当所选全部是文件夹时，在图标右键菜单中显示
    def get_file_items(self, *args):
        files = args[-1]
        if not files or not all(f.is_directory() for f in files):
            return []
        return self._build("file", files)

    # 文件夹内空白右键：作用于当前所在文件夹
    def get_background_items(self, *args):
        folder = args[-1]
        return self._build("background", [folder])
