import QtQuick
import ".."

// 加载中状态（共享组件）。旋转的 Material Symbols 进度图标 + 一行说明文字。
Item {
    id: root

    property string text: I18n.tr("正在加载…")
    property bool running: true

    /**
     * 整条父级链上的 visible 是否都为真。
     *
     * QML 的 visible 只表示自身，父项隐藏时子项仍为 true；而调用方普遍把本组件放进
     * `visible: page.loading` 的容器，加载完成后容器隐藏但实例不销毁（页面缓存、常驻
     * Loader 都会保留）。所以必须自己往上走一遍才能判断「是否真的显示着」。
     */
    readonly property bool _chainVisible: {
        let item = root
        while (item) {
            if (item.visible === false)
                return false
            item = item.parent
        }
        return true
    }

    /**
     * 只有真正显示时才转。
     *
     * 不绑可见性的无限动画会继续每帧写 rotation，把渲染线程一直唤醒重绘：停在静止
     * 页面也持续占 CPU，且访问过的页面越多、空转的实例越多。
     */
    readonly property bool _spinning: root.running && root._chainVisible

    implicitWidth: parent ? parent.width : 320
    implicitHeight: 160

    Column {
        anchors.centerIn: parent
        width: Math.min(root.width - 48, 300)
        spacing: Theme.spacingMd

        Item {
            width: parent.width
            height: 30

            NeriIcon {
                id: spinner

                anchors.centerIn: parent
                name: "progress_activity"
                iconSize: 30
                color: Theme.primary

                RotationAnimation on rotation {
                    running: root._spinning
                    loops: Animation.Infinite
                    from: 0
                    to: 360
                    duration: 900
                }
            }
        }

        Text {
            width: parent.width
            text: root.text
            horizontalAlignment: Text.AlignHCenter
            color: Theme.onSurfaceVariantColor
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textStyle("bodyMedium").size
        }
    }
}
