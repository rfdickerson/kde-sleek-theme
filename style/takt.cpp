#include <array>
#include <QApplication>
#include <QDockWidget>
#include <cmath>
#include <QListView>
#include <QMainWindow>
#include <QPainter>
#include <QProxyStyle>
#include <QStyleFactory>
#include <QStyleOption>
#include <QStylePlugin>
#include <QTimer>
#include <QWidget>

namespace {
constexpr QRgb ink = 0xff161616, paper = 0xffffffff, panel = 0xfff3f3f1;
constexpr QRgb line = 0xffd2d2cf, edge = 0xff858582;

bool inside(const QWidget *w, const char *type) {
    for (; w; w = w->parentWidget())
        if (w->inherits(type)) return true;
    return false;
}

double luminance(QColor c) {
    // Work in the same 8-bit space as the final painted pixels.
    static const auto linear = [] {
        std::array<double, 256> table{};
        for (int i = 0; i < 256; ++i) {
            const double x = i / 255.;
            table[i] = x <= .04045 ? x / 12.92 : std::pow((x + .055) / 1.055, 2.4);
        }
        return table;
    }();
    return .2126 * linear[c.red()] + .7152 * linear[c.green()] + .0722 * linear[c.blue()];
}

// Only adjust the painted indicator. Leave the user's palette and tints alone.
QColor indicatorColor(QColor accent, QColor surface) {
    const double limit = (luminance(surface) + .05) / 3 - .05;
    if (luminance(accent) <= limit) return accent;
    int low = 0, high = 256;
    auto scaled = [accent](int factor) {
        auto channel = [factor](int value) { return (value * factor + 128) / 256; };
        return QColor(channel(accent.red()), channel(accent.green()), channel(accent.blue()));
    };
    while (high - low > 1) {
        int mid = (low + high) / 2;
        if (luminance(scaled(mid)) <= limit) low = mid;
        else high = mid;
    }
    return scaled(low);
}

QColor markColor(QColor background) {
    return luminance(background) > .179 ? Qt::black : Qt::white;
}

void frame(QPainter *p, QRect r, QColor color) {
    p->fillRect(r.left(), r.top(), r.width(), 1, color);
    p->fillRect(r.left(), r.top(), 1, r.height(), color);
    p->fillRect(r.left(), r.bottom(), r.width(), 1, color);
    p->fillRect(r.right(), r.top(), 1, r.height(), color);
}

void focusFrame(QPainter *p, QRect r, QColor color) {
    frame(p, r, color);
    frame(p, r.adjusted(1,1,-1,-1), color);
}

class Takt final : public QProxyStyle {
public:
    Takt() : QProxyStyle(QStyleFactory::keys().contains("Breeze", Qt::CaseInsensitive)
                             ? "Breeze" : "Fusion") {}

    void polish(QApplication *app) override {
        QProxyStyle::polish(app);
        if (app->applicationName() != "dolphin") return;
        QFont font = app->font();
        font.setFamily("IBM Plex Sans");
        if (font.pointSizeF() > 0) font.setPointSizeF(qMax(10.5, font.pointSizeF()));
        app->setFont(font);
    }

    void polish(QPalette &pal) override {
        QProxyStyle::polish(pal);
        // Keep the desktop highlight pair, even if the host starts with a dark palette.
        pal.setColor(QPalette::Window, panel);
        pal.setColor(QPalette::Base, paper);
        pal.setColor(QPalette::AlternateBase, 0xfff6f6f5);
        pal.setColor(QPalette::Button, paper);
        for (auto role : {QPalette::WindowText, QPalette::Text, QPalette::ButtonText}) {
            pal.setColor(role, ink);
            pal.setColor(QPalette::Disabled, role, 0xff727272);
        }
        pal.setColor(QPalette::PlaceholderText, 0xff525252);
        // Preserve a readable user-specified pair. Only replace failing text.
        for (auto group : {QPalette::Active, QPalette::Inactive}) {
            const auto background = pal.color(group, QPalette::Highlight);
            const double a = luminance(background) + .05;
            const double b = luminance(pal.color(group, QPalette::HighlightedText)) + .05;
            if (qMax(a, b) < 4.5 * qMin(a, b))
                pal.setColor(group, QPalette::HighlightedText, markColor(background));
        }
        pal.setColor(QPalette::ToolTipBase, paper);
        pal.setColor(QPalette::ToolTipText, ink);
    }

    void polish(QWidget *w) override {
        QProxyStyle::polish(w);
        if (w->inherits("PlacesPanel") && inside(w, "DolphinMainWindow")) {
            auto *list = qobject_cast<QListView *>(w);
            // KIO's mouse event handler expects its own KFilePlacesViewDelegate.
            // Keep painting and hit testing together, including headings and eject buttons.
            if (list) {
                // Give an undersized default panel room for the labels, once.
                // Leave the dock freely resizable, including on narrow windows.
                QTimer::singleShot(0, list, [list] {
                    auto *window = qobject_cast<QMainWindow *>(list->window());
                    auto *dock = qobject_cast<QDockWidget *>(list->parentWidget());
                    if (window && dock && !dock->isFloating() && dock->width() <= list->sizeHint().width())
                        window->resizeDocks({dock}, {qMin(256, window->width()*2/5)}, Qt::Horizontal);
                });
            }
        }
        if (w->inherits("KCapacityBar") && inside(w, "DolphinStatusBar")) {
            auto pal = w->palette();
            pal.setColor(QPalette::Highlight, 0xff6f6f6f);
            w->setPalette(pal);
        }
        if (w->inherits("KItemListContainerViewport") || w->inherits("PlacesPanel")) {
            w->installEventFilter(this);
            applySelectionText(w);
        }
    }

    void unpolish(QWidget *w) override {
        if (w->inherits("PlacesPanel") || w->inherits("KItemListContainerViewport")) {
            w->removeEventFilter(this);
        }
        QProxyStyle::unpolish(w);
    }

    // Dolphin rebuilds the viewport palette when its window or split pane
    // gains focus. Keep the foreground paired with our light selection fill.
    static void applySelectionText(QWidget *w) {
        QPalette pal = w->palette();
        if (pal.color(QPalette::Active, QPalette::HighlightedText) == QColor(ink) &&
            pal.color(QPalette::Inactive, QPalette::HighlightedText) == QColor(ink)) return;
        pal.setColor(QPalette::HighlightedText, ink);
        w->setPalette(pal);
    }

    bool eventFilter(QObject *watched, QEvent *event) override {
        if (event->type() == QEvent::PaletteChange) {
            auto *w = qobject_cast<QWidget *>(watched);
            if (w && (w->inherits("KItemListContainerViewport") || w->inherits("PlacesPanel")))
                applySelectionText(w);
        }
        return QProxyStyle::eventFilter(watched, event);
    }

    int pixelMetric(PixelMetric metric, const QStyleOption *o, const QWidget *w) const override {
        switch (metric) {
        case PM_SizeGripSize:
            // In Icons mode Dolphin adds a 6px inset and a rounded-up text
            // line to the icon height, then uses this metric as both margins.
            if (!w && QCoreApplication::applicationName() == "dolphin")
                return qBound(16, 96 - 48 - 6 - qCeil(QFontMetricsF(QApplication::font()).lineSpacing()), 24);
            break;
        case PM_IndicatorWidth:
        case PM_IndicatorHeight:
        case PM_ExclusiveIndicatorWidth:
        case PM_ExclusiveIndicatorHeight: return 20;
        case PM_CheckBoxLabelSpacing:
        case PM_RadioButtonLabelSpacing:
            return 8;
        case PM_ScrollBarExtent: return 14;
        case PM_ScrollBarSliderMin: return 28;
        case PM_ToolBarIconSize: return 16;
        case PM_ToolBarItemSpacing: return 4;
        case PM_LayoutHorizontalSpacing:
        case PM_LayoutVerticalSpacing: return 8;
        default: break;
        }
        return QProxyStyle::pixelMetric(metric, o, w);
    }

    QSize sizeFromContents(ContentsType type, const QStyleOption *option, const QSize &size,
                           const QWidget *widget = nullptr) const override {
        QSize result = QProxyStyle::sizeFromContents(type, option, size, widget);
        if (type == CT_MenuItem) {
            const auto *item = qstyleoption_cast<const QStyleOptionMenuItem *>(option);
            if (item && (item->menuItemType == QStyleOptionMenuItem::Normal ||
                         item->menuItemType == QStyleOptionMenuItem::SubMenu))
                result.setHeight(qMax(result.height(), qMax(30, item->fontMetrics.height() + 10)));
        } else if (type == CT_PushButton && inside(widget, "QDialogButtonBox")) {
            result = result.expandedTo(QSize(88, qMax(32, size.height() + 10)));
        }
        return result;
    }

    void drawPrimitive(PrimitiveElement pe, const QStyleOption *o, QPainter *p,
                       const QWidget *w = nullptr) const override {
        const QRect r = o->rect;
        const auto state = o->state;
        const QColor raw = o->palette.highlight().color();
        const QColor accent = indicatorColor(raw, panel);
        if (pe == PE_Frame && w && w->inherits("QAbstractScrollArea")) {
            frame(p, r, (state & State_HasFocus) ? accent : QColor(line));
            return;
        }
        if (pe == PE_PanelLineEdit) {
            if (const auto *field = qstyleoption_cast<const QStyleOptionFrame *>(o)) {
                p->fillRect(r, field->palette.base());
                if (field->lineWidth > 0) drawPrimitive(PE_FrameLineEdit, o, p, w);
                return;
            }
        }
        if (pe == PE_PanelTipLabel) {
            p->fillRect(r, paper);
            frame(p, r, edge);
            return;
        }
        if (pe == PE_IndicatorBranch && (state & State_Children) && qMin(r.width(), r.height()) >= 10) {
            p->save();
            p->setRenderHint(QPainter::Antialiasing);
            p->translate(QRectF(r).center());
            if (state & State_Open) p->rotate(90);
            else if (o->direction == Qt::RightToLeft) p->rotate(180);
            const auto role = (state & State_Selected) && !inside(w, "KItemListContainer")
                ? QPalette::HighlightedText : QPalette::Text;
            const auto group = (state & State_Enabled) ? QPalette::Active : QPalette::Disabled;
            p->setPen(QPen(o->palette.color(group, role), 1.5, Qt::SolidLine, Qt::FlatCap, Qt::MiterJoin));
            p->drawPolyline(QPolygonF{QPointF(-2,-4), QPointF(2,0), QPointF(-2,4)});
            p->restore();
            return;
        }
        if (pe == PE_PanelStatusBar) {
            p->fillRect(r, panel);
            p->fillRect(r.left(), r.top(), r.width(), 1, line);
            return;
        }
        if (pe == PE_PanelMenu || pe == PE_FrameMenu) {
            if (pe == PE_PanelMenu) p->fillRect(r, paper);
            frame(p, r, edge);
            return;
        }
        if (pe == PE_FrameFocusRect && inside(w, "KItemListContainer")) {
            focusFrame(p, r, accent);
            return;
        }
        if (pe == PE_PanelItemViewItem && (state & (State_Selected | State_MouseOver | State_HasFocus))) {
            // KFilePlacesView passes a null widget to the style while drawing its viewport.
            const auto *item = qstyleoption_cast<const QStyleOptionViewItem *>(o);
            const QWidget *viewport = dynamic_cast<const QWidget *>(p->device());
            const auto *target = w ? w : (item && item->widget ? item->widget : viewport);
            const bool nav = inside(target, "PlacesPanel");
            if (!nav && !inside(target, "KItemListContainer"))
                return QProxyStyle::drawPrimitive(pe, o, p, w);
            const bool selected = state & State_Selected;
            QRect area = r;
            if (nav && viewport) {
                area.setLeft(-qRound(p->worldTransform().dx()));
                area.setWidth(viewport->width());
            }
            const QColor highlight = indicatorColor(nav && target ? target->palette().highlight().color() : raw,
                                                    selected ? 0xffdededb : 0xffeaeae8);
            if (selected || (state & State_MouseOver))
                p->fillRect(area, selected ? QColor(0xffdededb) : QColor(0xffeaeae8));
            if (selected && nav) {
                QRect rail(area.topLeft(), QSize(4, area.height()));
                p->fillRect(visualRect(o->direction, area, rail), highlight);
            }
            if (state & State_HasFocus) focusFrame(p, area, highlight);
            return;
        }
        if (pe == PE_IndicatorCheckBox || pe == PE_IndicatorRadioButton) {
            const bool active = state & (State_On | State_NoChange);
            const QColor fill = (state & State_Enabled) ? accent : QColor(edge);
            const auto box = alignedRect(o->direction, Qt::AlignCenter, QSize(16,16).boundedTo(r.size()), r);
            p->save();
            p->setRenderHint(QPainter::Antialiasing);
            const bool enabled = state & State_Enabled;
            if (enabled && (state & State_HasFocus) && r.width() >= 20 && r.height() >= 20)
                frame(p, box.adjusted(-2,-2,2,2), accent);
            p->setPen(enabled && (state & (State_HasFocus | State_MouseOver)) ? fill : QColor(edge));
            p->setBrush(QColor(paper));
            if (pe == PE_IndicatorRadioButton) {
                p->drawEllipse(box.adjusted(1,1,-1,-1));
                if (active) {
                    p->setPen(Qt::NoPen);
                    p->setBrush(fill);
                    p->drawEllipse(box.adjusted(4,4,-4,-4));
                }
            } else {
                p->fillRect(box, active ? fill : QColor(paper));
                if (!active) frame(p, box, p->pen().color());
                else {
                    p->translate(box.topLeft());
                    p->scale(box.width()/16., box.height()/16.);
                    p->setPen(QPen(markColor(fill), 2));
                    if (state & State_NoChange) p->drawLine(4,8,12,8);
                    else p->drawPolyline(QPolygon{QPoint(3,8), QPoint(7,12), QPoint(13,4)});
                }
            }
            p->restore();
            return;
        }
        if (pe == PE_PanelButtonCommand) {
            const auto *button = qstyleoption_cast<const QStyleOptionButton *>(o);
            if (button && (button->features & QStyleOptionButton::Flat) && !(state & (State_On|State_Sunken|State_MouseOver)))
                return QProxyStyle::drawPrimitive(pe, o, p, w);
            const bool down = state & (State_On | State_Sunken);
            p->fillRect(r, down ? 0xffe5e5e3 : (state & State_MouseOver) ? panel : paper);
            if (!(state & State_Enabled)) frame(p, r, line);
            else if (down || (state & State_HasFocus)) focusFrame(p, r, indicatorColor(raw, down ? 0xffe5e5e3 : panel));
            else frame(p, r, (state & State_MouseOver) ? ink : edge);
            return;
        }
        if (pe == PE_FrameLineEdit) {
            if (!(state & State_Enabled)) frame(p, r, line);
            else if (state & State_HasFocus) focusFrame(p, r, accent);
            else frame(p, r, (state & State_MouseOver) ? ink : edge);
            return;
        }
        QProxyStyle::drawPrimitive(pe, o, p, w);
    }

    void drawControl(ControlElement ce, const QStyleOption *o, QPainter *p,
                     const QWidget *w = nullptr) const override {
        // Breeze paints the whole button itself, bypassing PE_PanelButtonCommand.
        // Retain its label layout and leave menu buttons to its arrow handling.
        if (ce == CE_PushButton) {
            const auto *button = qstyleoption_cast<const QStyleOptionButton *>(o);
            if (button && !(button->features & (QStyleOptionButton::HasMenu | QStyleOptionButton::Flat |
                                                QStyleOptionButton::CommandLinkButton))) {
                drawPrimitive(PE_PanelButtonCommand, button, p, w);
                if ((button->features & QStyleOptionButton::DefaultButton) && (button->state & State_Enabled))
                    frame(p, button->rect, indicatorColor(button->palette.highlight().color(), panel));
                auto label = *button;
                label.rect = subElementRect(SE_PushButtonContents, button, w);
                QProxyStyle::drawControl(CE_PushButtonLabel, &label, p, w);
                return;
            }
        }
        if (ce == CE_TabBarTabShape) {
            const auto *tab = qstyleoption_cast<const QStyleOptionTab *>(o);
            if (tab) {
                const QRect r = tab->rect;
                const bool selected = tab->state & State_Selected;
                const bool hovered = (tab->state & State_MouseOver) && (tab->state & State_Enabled);
                p->fillRect(r, selected ? paper : hovered ? 0xffeaeae8 : panel);
                frame(p, r, line);
                if (selected || hovered) {
                    const int thickness = selected ? 3 : 1;
                    QRect indicator;
                    switch (tab->shape) {
                    case QTabBar::RoundedSouth:
                    case QTabBar::TriangularSouth:
                        indicator = QRect(r.left(), r.bottom() - thickness + 1, r.width(), thickness);
                        break;
                    case QTabBar::RoundedWest:
                    case QTabBar::TriangularWest:
                        indicator = QRect(r.left(), r.top(), thickness, r.height());
                        break;
                    case QTabBar::RoundedEast:
                    case QTabBar::TriangularEast:
                        indicator = QRect(r.right() - thickness + 1, r.top(), thickness, r.height());
                        break;
                    default:
                        indicator = QRect(r.left(), r.top(), r.width(), thickness);
                        break;
                    }
                    p->fillRect(indicator.intersected(r), indicatorColor(tab->palette.highlight().color(), selected ? panel : 0xffeaeae8));
                }
                return;
            }
        }
        if (ce == CE_ToolBar) {
            p->fillRect(o->rect, panel);
            return;
        }
        if (ce == CE_ScrollBarSlider) {
            const bool hot = (o->state & State_Enabled) && (o->state & (State_MouseOver | State_Sunken));
            const int inset = hot ? 2 : 4;
            const QRect r = (o->state & State_Horizontal) ? o->rect.adjusted(0,inset,0,-inset)
                                                         : o->rect.adjusted(inset,0,-inset,0);
            p->fillRect(r.isEmpty() ? o->rect : r, hot ? ink : edge);
            return;
        }
        if (ce == CE_MenuItem || ce == CE_MenuBarItem) {
            if (auto *item = qstyleoption_cast<const QStyleOptionMenuItem *>(o)) {
                const QRect area = item->rect;
                if (item->menuItemType == QStyleOptionMenuItem::Separator && item->text.isEmpty()) {
                    p->fillRect(area.left() + 12,
                                area.center().y(), qMax(0, area.width() - 24), 1, line);
                    return;
                }
                if ((item->state & State_Enabled) && (item->state & (State_Selected | State_Sunken))) {
                    const QColor accent = item->palette.highlight().color();
                    const auto tint = [](int channel) { return 255 - qRound(.13 * (255 - channel)); };
                    const QColor wash(tint(accent.red()), tint(accent.green()), tint(accent.blue()));
                    auto selected = *item;
                    // Draw only the native label, shortcut and check indicator.
                    selected.state &= ~(State_Selected | State_Sunken | State_MouseOver);
                    selected.palette.setColor(QPalette::Window, wash);
                    selected.palette.setColor(QPalette::Highlight, wash);
                    selected.palette.setColor(QPalette::HighlightedText, ink);
                    p->save();
                    p->fillRect(area, wash);
                    QProxyStyle::drawControl(ce, &selected, p, w);
                    const QRect rail(area.topLeft(), QSize(qMin(3, area.width()), area.height()));
                    p->fillRect(visualRect(item->direction, area, rail), indicatorColor(accent, wash));
                    p->restore();
                    return;
                }
            }
        }
        if (ce == CE_ProgressBar) {
            const auto *bar = qstyleoption_cast<const QStyleOptionProgressBar *>(o);
            if (bar && !bar->textVisible && bar->maximum > bar->minimum && (bar->state & State_Horizontal)) {
                const QRect track = alignedRect(bar->direction, Qt::AlignCenter,
                    QSize(bar->rect.width(), qMin(4, bar->rect.height())), bar->rect);
                p->fillRect(track, line);
                const double fraction = (double(bar->progress) - bar->minimum) / (double(bar->maximum) - bar->minimum);
                const int width = qRound(track.width() * qBound(0., fraction, 1.));
                const bool reverse = (bar->direction == Qt::RightToLeft) != bar->invertedAppearance;
                p->fillRect(reverse ? track.right()+1-width : track.left(), track.top(), width, track.height(),
                            indicatorColor(bar->palette.highlight().color(), line));
                return;
            }
        }
        if (ce == CE_HeaderSection) {
            p->fillRect(o->rect, (o->state & State_MouseOver) ? QColor(0xffe5e5e3) : QColor(panel));
            const QRect r = o->rect;
            p->fillRect(r.left(), r.bottom(), r.width(), 1, line);
            return;
        }
        if (ce == CE_HeaderLabel) {
            p->save();
            QFont f = p->font();
            f.setWeight(QFont::DemiBold);
            p->setFont(f);
            QProxyStyle::drawControl(ce, o, p, w);
            p->restore();
            return;
        }
        QProxyStyle::drawControl(ce, o, p, w);
    }
};
}

class TaktPlugin final : public QStylePlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID "org.qt-project.Qt.QStyleFactoryInterface" FILE "takt.json")
public:
    QStyle *create(const QString &key) override {
        return key.compare("Takt", Qt::CaseInsensitive) == 0 ? new Takt : nullptr;
    }
};

#include "takt.moc"
