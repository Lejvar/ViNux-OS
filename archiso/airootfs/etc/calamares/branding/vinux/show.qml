import QtQuick
import calamares.slideshow 1.0

Presentation {
    Slide {
        Image {
            anchors.centerIn: parent
            source: "logo.svg"
            width: Math.min(parent.width, parent.height) / 2
            height: width
            fillMode: Image.PreserveAspectFit
        }
    }
}
