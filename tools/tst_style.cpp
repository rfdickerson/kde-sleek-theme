// Run with QT_PLUGIN_PATH set to the output directory of style/build.sh.
#include <QApplication>
#include <QImage>
#include <QPainter>
#include <QStyleFactory>
#include <QStyleOption>
#include <QWidget>
#include <cassert>

// Qt-only stand-ins for the widget class names the style targets in Dolphin.
class KItemListContainer : public QWidget { Q_OBJECT };
class KItemListContainerViewport : public QWidget { Q_OBJECT };
class PlacesPanel : public QWidget { Q_OBJECT };

void testSelection(QStyle *style, const QPalette &palette) {
    KItemListContainer files;
    KItemListContainerViewport viewport;
    viewport.setParent(&files);
    viewport.ensurePolished();
    viewport.setPalette(palette);
    // Reproduce DolphinView resetting its palette when a pane becomes active.
    auto reset = palette;
    reset.setColor(QPalette::HighlightedText, Qt::white);
    viewport.setPalette(reset);
    assert(viewport.palette().highlightedText().color() == QColor("#161616"));
    assert(viewport.palette().highlight() == palette.highlight());

    PlacesPanel places;
    places.setPalette(palette);
    QImage image(100, 32, QImage::Format_ARGB32);
    QPainter painter(&image);
    QStyleOptionViewItem item;
    item.palette = palette;
    item.rect = image.rect();
    item.state = QStyle::State_Selected;
    const auto neutral = QColor("#dededb");
    const auto accent = palette.highlight().color();
    for (auto direction : {Qt::LeftToRight, Qt::RightToLeft}) {
        item.direction = direction;
        style->drawPrimitive(QStyle::PE_PanelItemViewItem, &item, &painter, &places);
        const int start = direction == Qt::LeftToRight ? 0 : 99;
        const int step = start == 0 ? 1 : -1;
        assert(image.pixelColor(start + step*3, 16) == accent);
        assert(image.pixelColor(start + step*4, 16) == neutral);
    }
    style->drawPrimitive(QStyle::PE_PanelItemViewItem, &item, &painter, &viewport);
    assert(image.pixelColor(0,0) == neutral);
    QStyleOptionFocusRect focus;
    focus.rect = image.rect();
    focus.palette = palette;
    focus.state = QStyle::State_HasFocus;
    style->drawPrimitive(QStyle::PE_FrameFocusRect, &focus, &painter, &viewport);
    assert(image.pixelColor(0,0) == accent);
    assert(image.pixelColor(1,1) == accent);
    assert(image.pixelColor(2,2) == neutral);
    assert(image.pixelColor(99,31) == accent);
}

void testFlatControls(QStyle *style, const QPalette &palette) {
    QImage image(100, 32, QImage::Format_ARGB32);
    QPainter painter(&image);
    QStyleOptionButton option;
    option.rect = image.rect();
    option.palette = palette;
    for (auto control : {QStyle::PE_PanelButtonCommand, QStyle::PE_FrameLineEdit}) {
        for (bool focused : {false, true}) {
            image.fill(Qt::white);
            option.state = QStyle::State_Enabled;
            if (focused) option.state |= QStyle::State_HasFocus;
            style->drawPrimitive(control, &option, &painter);
            const QColor stroke = focused ? palette.highlight().color() : QColor("#858582");
            assert(image.pixelColor(50, 0) == stroke);
            assert(image.pixelColor(50, 31) == stroke);
            assert(image.pixelColor(0, 16) == stroke);
            assert(image.pixelColor(99, 16) == stroke);
            assert(image.pixelColor(50, 1) == (focused ? stroke : QColor(Qt::white)));
            assert(image.pixelColor(50, 2) == Qt::white);
        }
    }
}

void testTabEdges(QStyle *style, const QPalette &palette) {
    QImage image(80, 36, QImage::Format_ARGB32);
    QStyleOptionTab tab;
    tab.rect = image.rect();
    tab.palette = palette;
    tab.state = QStyle::State_Enabled | QStyle::State_Selected;
    const QPoint edges[] = {{40, 1}, {40, 34}, {1, 18}, {78, 18}};
    const QTabBar::Shape shapes[] = {
        QTabBar::RoundedNorth, QTabBar::RoundedSouth, QTabBar::RoundedWest, QTabBar::RoundedEast
    };
    for (int i = 0; i < 4; ++i) {
        tab.shape = shapes[i];
        QPainter painter(&image);
        style->drawControl(QStyle::CE_TabBarTabShape, &tab, &painter);
        assert(image.pixelColor(edges[i]) == palette.highlight().color());
        assert(image.pixelColor(40, 18) == Qt::white);
    }
}

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    auto *style = QStyleFactory::create("Takt");
    assert(style);
    app.setStyle(style);
    assert(style->pixelMetric(QStyle::PM_ToolBarIconSize) == 16);
    QPalette palette;
    palette.setColor(QPalette::Window, Qt::black);
    palette.setColor(QPalette::Text, Qt::white);
    const QColor pink("#e22686");
    palette.setColor(QPalette::Highlight, pink);
    style->polish(palette);
    assert(palette.window().color().lightness() > 220);
    assert(palette.text().color().lightness() < 40);
    assert(palette.highlight().color() == pink);
    testSelection(style, palette);
    testFlatControls(style, palette);
    testTabEdges(style, palette);

    QImage image(100,20,QImage::Format_ARGB32);
    QStyleOptionProgressBar bar;
    bar.rect = image.rect();
    bar.state = QStyle::State_Horizontal | QStyle::State_Enabled;
    bar.palette = palette;
    bar.minimum = 0;
    bar.maximum = 100;
    bar.progress = 25;
    bar.textVisible = false;
    for (auto direction : {Qt::LeftToRight, Qt::RightToLeft}) {
        bar.direction = direction;
        for (bool inverted : {true, false}) {
            image.fill(Qt::white);
            QPainter painter(&image);
            bar.invertedAppearance = inverted;
            style->drawControl(QStyle::CE_ProgressBar, &bar, &painter);
            const bool reverse = (direction == Qt::RightToLeft) != inverted;
            assert(image.pixelColor(reverse ? 75 : 24, 8) == pink);
            assert(image.pixelColor(reverse ? 74 : 25, 8) != pink);
            assert(image.pixelColor(reverse ? 75 : 24, 7) == Qt::white);
        }
    }
}

#include "tst_style.moc"
