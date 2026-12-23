# Audacity rules for muse/tools/agents/check.cmake; the shared ones are in
# muse/tools/agents/rules/. Syntax: muse/tools/agents/diff_rules.cmake

set(_tr "(qsTrc|qtrc|mtrc|trc|TranslatableString)")

muse_rule(tr-concat error "don't build a sentence from translated parts: use one string with %1"
    FILES "^src/.*\\.(h|cpp|qml)$" CODE_ONLY
    LINE "(${_tr}\\([^()]*\\) *\\+ *[\"a-zA-Z(]|[\"a-zA-Z)] *\\+ *(muse::)?${_tr}\\()"
    NOT_LINE "\\*\\.|\\(\\*\\)")
muse_rule(tr-space error "no leading or trailing space in a translated string"
    FILES "^src/.*\\.(h|cpp|qml)$" CODE_ONLY
    LINE "${_tr}\\(\"[^\"]*\", *\"( [^\"]*\"|[^\"]* \" *[,)])")
muse_rule(tr-comment warning "explain the placeholder to translators: //: comment above the string"
    FILES "^src/.*\\.(h|cpp|qml)$"
    LINE "${_tr}\\(.*%[1-9n]" NOT_LINE "\"%[0-9n] ?(Hz|kHz|MB|GB|KB|dB|%|s|ms|x)?\"|//:|/\\*:" NOT_PREV "//:|/\\*:")
muse_rule(ret-text warning "text of an error the user can see goes through trc()"
    FILES "^src/.*\\.cpp$" NOT_FILES "/tests/" CODE_ONLY
    LINE "make_ret\\([^\"]*, *(std::string\\()?\"[^\"]*[a-z] [^\"]*\"" NOT_LINE "trc\\(")
muse_rule(actions-removed error "the actions system is gone: use muse::rcommand"
    FILES "^src/.*\\.(h|cpp|qml)$" CODE_ONLY
    LINE "(action://|IActionsDispatcher|dispatcher\\(\\)->reg\\()")
muse_rule(qt-in-core warning "Qt type outside view and QML code: is there a muse type for it?"
    FILES "^src/([^/]*/i[a-z]*\\.h|[^/]*/internal/.*\\.(h|cpp))$" NOT_FILES "/(view|qml|platform|tests|au3)/"
    LINE "^#include <Q")
muse_rule(au3-in-config warning "keep au3 out of configuration classes: go through an adapter in au3wrap"
    FILES "configuration\\.(h|cpp)$"
    LINE "^#include \"(au3-|au3wrap)")
