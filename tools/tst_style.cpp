// Run with QT_PLUGIN_PATH set to the output directory of style/build.sh.
#include <QApplication>
#include <QImage>
#include <QListView>
#include <QStyledItemDelegate>
#include <QStandardItemModel>
#include <QPainter>
#include <QStyleFactory>
#include <QStyleOption>
#include <QWidget>
#include <cassert>

// Qt-only stand-ins for the widget class names the style targets in Dolphin.
class KItemListContainer : public QWidget { Q_OBJECT };
class KItemListContainerViewport : public QWidget { Q_OBJECT };
class PlacesPanel : public QListView { Q_OBJECT };
class DolphinMainWindow : public QWidget { Q_OBJECT };
class KFilePlacesViewDelegate : public QStyledItemDelegate { Q_OBJECT };

void testPlacesDelegate(QStyle *style) {
    // KIO uses this exact delegate for header hit testing on mouse presses.
    DolphinMainWindow window;
    KFilePlacesViewDelegate native;
    QStandardItemModel model;
    model.setItemRoleNames({{Qt::UserRole, "group"}});
    PlacesPanel places;
    places.setParent(&window);
    places.setModel(&model);
    places.setItemDelegate(&native);
    places.ensurePolished();
    assert(places.itemDelegate() == &native);
    style->unpolish(&places);
    style->polish(&places);
    assert(places.itemDelegate() == &native);
}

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

void testDetails(QStyle *style, const QPalette &palette) {
    QImage image(120, 32, QImage::Format_ARGB32);
    QPainter painter(&image);
    QStyleOptionMenuItem menu;
    menu.rect = image.rect();
    menu.palette = palette;
    menu.state = QStyle::State_Enabled | QStyle::State_Selected;
    menu.menuItemType = QStyleOptionMenuItem::Normal;
    menu.text = "Open";
    assert(style->sizeFromContents(QStyle::CT_MenuItem, &menu, QSize(40, 12)).height() >= 30);
    for (auto direction : {Qt::LeftToRight, Qt::RightToLeft}) {
        menu.direction = direction;
        for (auto color : {QColor("#175595"), QColor("#e22686")}) {
            menu.palette.setColor(QPalette::Highlight, color);
            style->drawControl(QStyle::CE_MenuItem, &menu, &painter);
            const int rail = direction == Qt::LeftToRight ? 0 : 119;
            assert(image.pixelColor(rail, 16) == color);
            assert(image.pixelColor(4, 1) == image.pixelColor(115, 30));
        }
    }
    QStyleOptionButton button;
    button.rect = image.rect();
    button.palette = palette;
    button.state = QStyle::State_Enabled | QStyle::State_HasFocus;
    style->drawControl(QStyle::CE_PushButton, &button, &painter);
    assert(image.pixelColor(0, 0) == palette.highlight().color());
    button.state = QStyle::State_None;
    style->drawControl(QStyle::CE_PushButton, &button, &painter);
    assert(image.pixelColor(0, 0) == QColor("#d2d2cf"));
    style->drawPrimitive(QStyle::PE_PanelTipLabel, &button, &painter);
    assert(image.pixelColor(0, 0) == QColor("#858582"));
    assert(image.pixelColor(1, 1) == QColor(Qt::white));

    button.rect = QRect(0, 0, 20, 20);
    button.state = QStyle::State_Enabled | QStyle::State_HasFocus | QStyle::State_On;
    for (auto indicator : {QStyle::PE_IndicatorCheckBox, QStyle::PE_IndicatorRadioButton}) {
        image.fill(Qt::white);
        style->drawPrimitive(indicator, &button, &painter);
        assert(image.pixelColor(0, 10) == palette.highlight().color());
        assert(image.pixelColor(1, 10) == QColor(Qt::white));
    }
    QStyleOptionSlider slider;
    slider.rect = QRect(0, 0, 14, 32);
    slider.state = QStyle::State_Enabled;
    image.fill(Qt::white);
    style->drawControl(QStyle::CE_ScrollBarSlider, &slider, &painter);
    assert(image.pixelColor(3, 16) == QColor(Qt::white));
    assert(image.pixelColor(4, 16) == QColor("#858582"));
    slider.state |= QStyle::State_MouseOver;
    style->drawControl(QStyle::CE_ScrollBarSlider, &slider, &painter);
    assert(image.pixelColor(2, 16) == QColor("#161616"));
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
    QPalette light = palette;
    light.setColor(QPalette::Highlight, QColor("#ef75b8"));
    light.setColor(QPalette::HighlightedText, Qt::white);
    style->polish(light);
    assert(light.highlight().color() == QColor("#ef75b8"));
    assert(light.highlightedText().color() == Qt::black);
    QImage sample(100, 32, QImage::Format_ARGB32);
    QPainter detail(&sample);
    QStyleOptionViewItem location;
    location.rect = sample.rect();
    location.state = QStyle::State_Selected;
    location.palette = light;
    PlacesPanel nav;
    nav.setPalette(light);
    style->drawPrimitive(QStyle::PE_PanelItemViewItem, &location, &detail, &nav);
    assert(sample.pixelColor(0, 12) == QColor("#be5d93"));
    location.state = QStyle::State_HasFocus | QStyle::State_Enabled;
    style->drawPrimitive(QStyle::PE_FrameLineEdit, &location, &detail);
    assert(sample.pixelColor(0, 12) == QColor("#d367a2"));
    detail.end();
    testPlacesDelegate(style);
    testSelection(style, palette);
    testFlatControls(style, palette);
    testTabEdges(style, palette);
    testDetails(style, palette);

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
            assert(image.pixelColor(reverse ? 75 : 24, 8) == QColor("#db2582"));
            assert(image.pixelColor(reverse ? 74 : 25, 8) != pink);
            assert(image.pixelColor(reverse ? 75 : 24, 7) == Qt::white);
        }
    }
}

#include "tst_style.moc"
