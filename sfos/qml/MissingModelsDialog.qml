/* Copyright (C) 2026 Michal Kosciesza <michal@mkiol.net>
*
* This Source Code Form is subject to the terms of the Mozilla Public
* License, v. 2.0. If a copy of the MPL was not distributed with this
* file, You can obtain one at http://mozilla.org/MPL/2.0/.
*/

import QtQuick 2.0
import Sailfish.Silica 1.0

Dialog {
    id: root

    property var models: []
    property alias disableOnCancel: disableOnCancelTextSwitch.checked

    allowedOrientations: Orientation.All

    onAccepted: {
        // re-download all missing models
        for (var i = 0; i < models.length; ++i) {
            service.download_model(models[i]["model_id"]);
        }
    }

    onRejected: {
        if (disableOnCancel) {
            // disable all missing models
            for (var i = 0; i < models.length; ++i) {
                service.delete_model(models[i]["model_id"]);
            }
        }
    }

    SilicaFlickable {
        width: parent.width
        height: parent.height
        contentHeight: column.height
        clip: true

        Column {
            id: column

            width: parent.width
            spacing: Theme.paddingLarge

            DialogHeader {
                title: qsTr("Missing models detected!")
                acceptText: qsTranslate("LangsPage", "Download")
                cancelText: root.disableOnCancel ? qsTranslate("LangsPage", "Disable") : defaultCancelText
            }

            PaddedLabel {
                wrapMode: Text.Wrap
                text: qsTr("Some of the models below are missing files or need an update.") + " " +
                      qsTr("Re-download them to keep using these models, or disable them.")
            }

            Repeater {
                model: root.models

                PaddedLabel {
                    wrapMode: Text.NoWrap
                    truncationMode: TruncationMode.Fade
                    font.italic: true
                    text: modelData["name"]
                }
            }

            TextSwitch {
                id: disableOnCancelTextSwitch
                checked: true
                automaticCheck: true
                text: qsTr("Disable models with missing files on cancel")
            }
        }

        VerticalScrollDecorator {}
    }
}
