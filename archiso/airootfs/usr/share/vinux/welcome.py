"""Native ViNux Welcome window."""

import sys

from PyQt6.QtCore import QProcess, QUrl
from PyQt6.QtGui import QDesktopServices, QIcon
from PyQt6.QtWidgets import QApplication, QLabel, QPushButton, QVBoxLayout, QWidget

from graphics import detect

STYLE = """
QWidget { background: #101217; color: #f1f3f8; font-size: 15px; }
QLabel#title { color: #91a9ff; font-size: 30px; font-weight: bold; }
QLabel#version { color: #aab1c3; }
QPushButton { background: #252b38; border: 1px solid #394154;
              border-radius: 6px; padding: 8px; }
QPushButton:hover, QPushButton:focus { border-color: #91a9ff; }
"""


def main():
    app = QApplication(sys.argv)
    app.setApplicationName("ViNux Welcome")
    app.setWindowIcon(QIcon.fromTheme("vinux"))
    app.setStyleSheet(STYLE)

    window = QWidget()
    window.setWindowTitle("ViNux Welcome")
    window.resize(540, 420)
    layout = QVBoxLayout(window)
    layout.setContentsMargins(26, 22, 26, 22)
    layout.setSpacing(12)

    def label(text, name=""):
        widget = QLabel(text)
        widget.setObjectName(name)
        widget.setWordWrap(True)
        layout.addWidget(widget)

    def button(text, action):
        widget = QPushButton(text)
        widget.clicked.connect(action)
        layout.addWidget(widget)

    label("Welcome to ViNux OS", "title")
    label("0.0.5-dev", "version")
    hardware = detect()
    label("Hybrid graphics" if hardware["hybrid"] else "Graphics")
    for gpu in hardware["devices"]:
        kind = " (virtual)" if gpu["virtual"] else ""
        driver = gpu["driver"] or "no kernel driver bound"
        label(f"{gpu['vendor']}{kind} {gpu['device']} · {driver}")
    if not hardware["devices"]:
        label("No PCI display devices detected.")

    label("Steam launch options for GameMode and MangoHud\n"
          "gamemoderun mangohud %command%")
    status = QLabel()
    status.setWordWrap(True)

    def launch_steam():
        started, _ = QProcess.startDetached("/usr/bin/steam", [])
        status.setText("" if started else "Steam could not start.")

    button("Open Steam", launch_steam)
    button("Project and feedback", lambda: QDesktopServices.openUrl(
        QUrl("https://github.com/Lejvar/ViNux-OS")))
    layout.addWidget(status)
    layout.addStretch()
    window.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
