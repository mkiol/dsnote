/* Copyright (C) 2021-2026 Michal Kosciesza <michal@mkiol.net>
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: root

    // status values:
    // 0 - idle
    // 1 - speech detected,
    // 2 - processing
    // 3 - initializing,
    // 4 - speech playing
    // 5 - speech paused
    property int status: 0

    property color color: Theme.primaryColor
    property bool off: false

    height: width * 0.55

    Component {
        id: waveIndicator
        Rectangle {
            id: waveRect
            property double value: {
                if (model.modelData === 0)
                    return 0.5
                if (model.modelData === 1)
                    return 1.0
                if (model.modelData === 2)
                    return 0.5
            }

            radius: root.width / 8
            y: (root.height - height) / 2
            color: root.color
            width: root.width / 6
            height: root.height * value
            opacity: root.status !== 0 ? 1.0 : 0.5
            Behavior on opacity { FadeAnimator { duration: 100 } }

            SequentialAnimation {
                running: root.status === 1 || root.status === 4
                loops: Animation.Infinite
                alwaysRunToEnd: true

                NumberAnimation {
                    target: waveRect
                    properties: "value"
                    from: model.modelData === 1 ? 1.0 : 0.5
                    to: model.modelData === 1 ? 0.5 : 1.0

                    duration: 200
                    easing {type: Easing.OutBack}
                }
                NumberAnimation {
                    target: waveRect
                    properties: "value"
                    from: model.modelData === 1 ? 0.5 : 1.0
                    to: model.modelData === 1 ? 1.0 : 0.5

                    duration: 200
                    easing {type: Easing.OutBack}
                }
            }
        }
    }

    Component {
        id: squareIndicator
        Rectangle {
            id: squareRect
            property int value: 0
            property int vid: {
                switch(model.modelData) {
                case 0:
                case 1:
                    return model.modelData
                case 2:
                    return model.modelData + 1
                case 3:
                   return model.modelData - 1
                }
            }

            radius: root.width / 8
            color: root.color
            opacity: value == vid ? 1.0 : 0.0
            Behavior on opacity { FadeAnimator {} }

            width: root.width / 4
            height: root.height / 4

            NumberAnimation {
                loops: Animation.Infinite
                running: root.status === 2 || root.status === 3
                target: squareRect
                properties: "value"
                from: 0
                to: 3
                duration: 600
            }
        }
    }

    Row {
        id: waveWidget

        visible: root.status === 0 || root.status === 1 ||
                 root.status === 4 || root.status === 5
        x: root.width / 8
        spacing: root.width / 8
        Repeater {
            delegate: waveIndicator
            model: 3
        }
    }

    SequentialAnimation {
        running: root.status === 5
        loops: Animation.Infinite
        alwaysRunToEnd: true

        NumberAnimation {
            target: waveWidget
            properties: "opacity"
            from: 1.0
            to: 0.0
            duration: 500
        }
        NumberAnimation {
            target: waveWidget
            properties: "opacity"
            from: 0.0
            to: 1.0
            duration: 500
        }
    }

    Grid {
        visible: root.status === 2 || root.status === 3
        columns: 2
        anchors.centerIn: parent
        spacing: root.width / 8
        Repeater {
            delegate: squareIndicator
            model: 4
        }
    }

    Rectangle {
        visible: root.off
        anchors.centerIn: parent
        width: root.width
        height: 2
        radius: height
        rotation: 45
        color: root.color
    }
}
