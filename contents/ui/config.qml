import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import org.kde.plasma.plasmoid

Kirigami.FormLayout {
    id: root

    property alias cfg_BackgroundMode: modeCombo.currentIndex
    property alias cfg_BackgroundColor: bgColorButton.color
    property alias cfg_ImagePath: imagePathField.text
    property alias cfg_SnowOpacity: opacitySlider.value
    property alias cfg_ShowSnow: showSnowCheck.checked
    property alias cfg_SoftGlow: softGlowCheck.checked
    property alias cfg_FillMode: fillModeCombo.currentIndex
    property alias cfg_SnowAmount: snowAmountSpin.value
    property alias cfg_SnowSize: sizeSlider.value
    property alias cfg_AnimationSpeed: speedSlider.value
    property alias cfg_WindStrength: windSlider.value
    

    ComboBox {
        id: modeCombo
        Kirigami.FormData.label: "Background:"
        model: ["Solid color", "Image"]
    }

    KQuickControls.ColorButton {
        id: bgColorButton
        Kirigami.FormData.label: "Color:"
        dialogTitle: "Choose background color"
        showAlphaChannel: false
        visible: modeCombo.currentIndex === 0
        enabled: modeCombo.currentIndex === 0
    }

    RowLayout {
        Kirigami.FormData.label: "Image:"
        visible: modeCombo.currentIndex === 1
        enabled: modeCombo.currentIndex === 1
        Layout.fillWidth: true

        TextField {
            id: imagePathField
            Layout.fillWidth: true
            placeholderText: "/path/to/wallpaper.jpg"
            readOnly: false
        }

        Button {
            text: "Browse…"
            onClicked: fileDialog.open()
        }
    }

    FileDialog {
        id: fileDialog
        title: "Select wallpaper image"
        nameFilters: ["Image files (*.png *.jpg *.jpeg *.webp *.bmp *.tif *.tiff)", "All files (*)"]
        onAccepted: {
            var path = selectedFile.toString()
            if (path.indexOf("file://") === 0)
                path = path.substring(7)
            imagePathField.text = path
        }
    }

    ComboBox {
        id: fillModeCombo
        Kirigami.FormData.label: "Positioning:"
        visible: modeCombo.currentIndex === 1
        enabled: modeCombo.currentIndex === 1
        model: [
            "Stretch",
            "Preserve aspect fit",
            "Preserve aspect crop",
            "Tile",
            "Tile vertically",
            "Tile horizontally",
            "Pad"
        ]
        // Maps to Image.fillMode values: Stretch=0, PreserveAspectFit=1, PreserveAspectCrop=2, Tile=3, TileVertically=4, TileHorizontally=5, Pad=6
    }

    SpinBox {
        id: snowAmountSpin
        Kirigami.FormData.label: "Snowflakes:"
        from: 10
        to: 250
        stepSize: 10
    }

    Slider {
        id: sizeSlider
        Kirigami.FormData.label: "Snowflake size:"
        from: 0.4
        to: 2.5
        stepSize: 0.1
        live: true
    }
    Label {
        text: sizeSlider.value.toFixed(1) + "×"
        Layout.alignment: Qt.AlignHCenter
    }

    Slider {
        id: speedSlider
        Kirigami.FormData.label: "Fall speed:"
        from: 0.2
        to: 3.0
        stepSize: 0.1
        live: true
    }
    Label {
        text: speedSlider.value.toFixed(1) + "×"
        Layout.alignment: Qt.AlignHCenter
    }

    Slider {
        id: windSlider
        Kirigami.FormData.label: "Wind:"
        from: 0.0
        to: 2.0
        stepSize: 0.1
        live: true
    }
    Label {
        text: windSlider.value.toFixed(1)
        Layout.alignment: Qt.AlignHCenter
    }

    Slider {
        id: opacitySlider
        Kirigami.FormData.label: "Opacity:"
        from: 0.2
        to: 1.0
        stepSize: 0.05
        live: true
    }
    Label {
        text: Math.round(opacitySlider.value * 100) + "%"
        Layout.alignment: Qt.AlignHCenter
    }

    CheckBox {
        id: showSnowCheck
        Kirigami.FormData.label: "Falling snow:"
        text: "Enabled"
    }

    CheckBox {
        id: softGlowCheck
        Kirigami.FormData.label: "Soft glow:"
        text: "Enabled"
    }
}
