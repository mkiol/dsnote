/* Copyright (C) 2026 Michal Kosciesza <michal@mkiol.net>
*
* This Source Code Form is subject to the terms of the Mozilla Public
* License, v. 2.0. If a copy of the MPL was not distributed with this
* file, You can obtain one at http://mozilla.org/MPL/2.0/.
*/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

HelpDialog {
    id: root

    property var models: []

    title: qsTr("Missing models detected!")
    standardButtons: Dialog.NoButton

    onAccepted: {
        // re-download all missing models
        for (var i = 0; i < models.length; ++i) {
            service.download_model(models[i]["model_id"])
        }
    }

    onDiscarded: {
        // disable all missing models
        for (var i = 0; i < models.length; ++i) {
            service.delete_model(models[i]["model_id"])
        }
    }

    footer: DialogButtonBox {
        Button {
            text: qsTranslate("LangsPage", "Download")
            icon.name: "folder-download-symbolic"
            DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
        }
        Button {
            text: qsTranslate("LangsPage", "Disable")
            icon.name: "list-remove-symbolic"
            DialogButtonBox.buttonRole: DialogButtonBox.DestructiveRole
        }
        Button {
            text: qsTr("Decide Later")
            icon.name: "window-close-symbolic"
            DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
        }
    }

    Label {
        Layout.fillWidth: true
        wrapMode: Text.Wrap

        text: qsTr("Some of the models below are missing files or need an update.") + " " +
              qsTr("Re-download them to keep using these models, or disable them.")
    }

    Item {
        width: 1
        height: 1
    }

    Repeater {
        model: root.models
        RichLabel {
            Layout.fillWidth: true
            wrapMode: Text.Wrap

            text: "<i>" + modelData["name"] + "</i>"
        }
    }
}
