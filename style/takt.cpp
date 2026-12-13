#include <QApplication>
#include <QDockWidget>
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

// Keep KIO's live capacity checks, low-space warnings, eject actions and tooltips.
// Its delegate paints the section and first place together with the same font.
class PlacesDelegate final : public QAbstractItemDelegate {
    QListView *view;
    QAbstractItemDelegate *native;
    int groupRole, hiddenRole, capacityRole, ejectRole;

    bool startsGroup(const QModelIndex &index) const {
        int row = index.row() - 1;
        while (row >= 0 && view->isRowHidden(row)) --row;
        return !view->isRowHidden(index.row()) &&
               (row < 0 || index.siblingAtRow(row).data(groupRole) != index.data(groupRole));
    }

    int rowHeight(const QModelIndex &index) const {
        return qMax(capacityRole >= 0 && index.data(capacityRole).toBool() ? 48 : 32,
                    qMax(view->iconSize().height(), view->fontMetrics().height()) + 8);
    }

public:
    explicit PlacesDelegate(QListView *list, const QHash<int,QByteArray> &roles)
        : QAbstractItemDelegate(list), view(list), native(list->itemDelegate()),
          groupRole(roles.key("group", -1)), hiddenRole(roles.key("isGroupHidden", -1)),
          capacityRole(roles.key("isCapacityBarRecommended", -1)),
          ejectRole(roles.key("isTeardownOverlayRecommended", -1)) {}

    QSize sizeHint(const QStyleOptionViewItem &option, const QModelIndex &index) const override {
        const int header = startsGroup(index) ? qMax(40, view->fontMetrics().height() + 16) : 0;
        return QSize(option.rect.width(), header + rowHeight(index));
    }

    void paint(QPainter *p, const QStyleOptionViewItem &option, const QModelIndex &index) const override {
        if (p->device() != view->viewport() || option.rect.width() < 96)
            return native->paint(p, option, index);
        p->save();
        auto opt = option;
        const bool rtl = opt.direction == Qt::RightToLeft;
        const int header = opt.rect.height() - rowHeight(index);
        if (header > 0 && startsGroup(index) && !index.data(hiddenRole).toBool()) {
            const QRect label = opt.rect.adjusted(16, 16, -16, 0);
            QFont font = opt.font;
            font.setPointSizeF(qMax(9., font.pointSizeF() - 1.5));
            font.setWeight(QFont::DemiBold);
            p->setFont(font);
            p->setPen(QColor(0xff525252));
            p->drawText(label.left(), label.top(), label.width(), header - 24,
                        Qt::AlignLeading | Qt::AlignVCenter,
                        p->fontMetrics().elidedText(index.data(groupRole).toString(), Qt::ElideRight, label.width()));
            // Clip just the native heading. KIO reserves the view font plus
            // three 4px margins at the start of a group.
            p->setClipRect(opt.rect.adjusted(0, header, 0, 0), Qt::IntersectClip);
            opt.rect.setTop(opt.rect.top() + header - view->fontMetrics().height() - 3*(4 + view->spacing()));
        }
        if (opt.state & QStyle::State_Selected) opt.font.setWeight(QFont::DemiBold);
        opt.fontMetrics = QFontMetrics(opt.font);
        p->setFont(opt.font);
        opt.palette.setColor(QPalette::Highlight, 0xff6f6f6f);
        // KIO positions icons relative to the row and text relative to the
        // viewport. Inset both while leaving the eject button at its hit area.
        const bool eject = index.data(ejectRole).toBool();
        const int offset = rtl ? (eject ? 0 : 8) : (eject ? 12 : 24);
        p->translate(offset, 0);
        const int inset = eject ? 0 : 20;
        opt.rect = QStyle::visualRect(opt.direction, option.rect,
            option.rect.adjusted(12, opt.rect.top() - option.rect.top(), -inset, 0)).translated(-offset, 0);
        native->paint(p, opt, index);
        p->restore();
    }

    bool helpEvent(QHelpEvent *event, QAbstractItemView *v, const QStyleOptionViewItem &option,
                   const QModelIndex &index) override {
        return native->helpEvent(event, v, option, index);
    }

    QAbstractItemDelegate *original() const { return native; }
};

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
    }

    void polish(QWidget *w) override {
        QProxyStyle::polish(w);
        if (w->inherits("PlacesPanel") && inside(w, "DolphinMainWindow")) {
            auto *list = qobject_cast<QListView *>(w);
            if (list && list->model() && list->itemDelegate() &&
                list->itemDelegate()->inherits("KFilePlacesViewDelegate")) {
                const auto roles = list->model()->roleNames();
                if (roles.key("group", -1) >= 0)
                    list->setItemDelegate(new PlacesDelegate(list, roles));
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
            if (auto *list = qobject_cast<QListView *>(w)) {
                if (auto *delegate = dynamic_cast<PlacesDelegate *>(list->itemDelegate())) {
                    list->setItemDelegate(delegate->original());
                    delegate->deleteLater();
                }
            }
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
        case PM_ToolBarIconSize: return 16;
        case PM_ToolBarItemSpacing: return 4;
        case PM_LayoutHorizontalSpacing:
        case PM_LayoutVerticalSpacing: return 8;
        default: break;
        }
        return QProxyStyle::pixelMetric(metric, o, w);
    }

    void drawPrimitive(PrimitiveElement pe, const QStyleOption *o, QPainter *p,
                       const QWidget *w = nullptr) const override {
        const QRect r = o->rect;
        const auto state = o->state;
        const QColor accent = o->palette.highlight().color();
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
            const QColor highlight = nav && target ? target->palette().highlight().color() : accent;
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
            p->setPen((state & (State_HasFocus | State_MouseOver)) ? fill : QColor(edge));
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
                    p->setPen(QPen(fill.lightnessF() > .65 ? Qt::black : Qt::white, 2));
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
            if (down || (state & State_HasFocus)) focusFrame(p, r, accent);
            else frame(p, r, (state & State_MouseOver) ? ink : edge);
            return;
        }
        if (pe == PE_FrameLineEdit) {
            if (state & State_HasFocus) focusFrame(p, r, accent);
            else frame(p, r, (state & State_MouseOver) ? ink : edge);
            return;
        }
        QProxyStyle::drawPrimitive(pe, o, p, w);
    }

    void drawControl(ControlElement ce, const QStyleOption *o, QPainter *p,
                     const QWidget *w = nullptr) const override {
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
                    p->fillRect(indicator.intersected(r), tab->palette.highlight());
                }
                return;
            }
        }
        if (ce == CE_ToolBar) {
            p->fillRect(o->rect, panel);
            return;
        }
        if (ce == CE_ScrollBarSlider) {
            const QRect r = o->rect.adjusted(1,1,-1,-1);
            p->fillRect(r, o->state & (State_MouseOver | State_Sunken) ? ink : edge);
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
                    constexpr QRgb plum = 0xff70435f, plumTint = 0xfff0e6ed;
                    auto selected = *item;
                    selected.palette.setColor(QPalette::Highlight, plumTint);
                    selected.palette.setColor(QPalette::HighlightedText, ink);
                    p->save();
                    p->fillRect(area, plumTint);
                    QProxyStyle::drawControl(ce, &selected, p, w);
                    const QRect rail(area.topLeft(), QSize(qMin(3, area.width()), area.height()));
                    p->fillRect(visualRect(item->direction, area, rail), plum);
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
                            bar->palette.highlight());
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
