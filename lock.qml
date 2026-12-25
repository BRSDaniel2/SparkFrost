//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// SparkFrost's lock screen on its own (Settings → System → Privacy), for
// compositors with ext-session-lock. A program apart from the shell, so
// nothing that happens to the shell can open it, and the compositor keeps the
// screen locked should this one stop. Inside Ryoku, Ryoku locks and only the
// face is ours (lock/Main.qml). Run it with:  qs -p /path/to/sparkfrost/lock.qml

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import "common"
import "lock"

ShellRoot {
    id: root

    property string phase: "idle"
    property string message: ""
    property string word: ""

    function check(password) {
        if (root.phase === "busy" || root.phase === "ok")
            return;
        root.message = "";
        root.word = password;
        root.phase = "busy";
        if (!pam.start())
            root.fail("lockBroken");
    }
    function fail(why) {
        root.word = "";
        root.message = I18n.t(why);
        root.phase = "failed";
    }

    // It locks only where the password can be checked; else the caller goes
    // on to another locker.
    Process {
        command: ["test", "-r", "/etc/pam.d/login"]
        running: true
        onExited: code => {
            if (code === 0)
                lock.locked = true;
            else
                Qt.exit(3);
        }
    }

    Handover {
        id: shell
    }

    PamContext {
        id: pam
        config: "login"
        onPamMessage: {
            if (!pam.responseRequired)
                return;
            pam.respond(root.word);
            root.word = "";
        }
        onCompleted: result => {
            if (result !== PamResult.Success) {
                root.fail("lockWrong");
                return;
            }
            root.phase = "ok";
            shell.say("ok");
            goodbye.start();
        }
        onError: root.fail("lockBroken")
    }
    Timer {
        id: goodbye
        interval: 260
        onTriggered: {
            lock.locked = false;
            Qt.quit();
        }
    }

    WlSessionLock {
        id: lock

        WlSessionLockSurface {
            color: "black"
            LockFace {
                anchors.fill: parent
                user: Quickshell.env("USER") ?? ""
                phase: root.phase
                message: root.message
                onEntered: password => root.check(password)
                onBegan: shell.say("near")
            }
        }
    }
}
