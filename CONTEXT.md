# thousandgloss

A Flutter app for learning and reciting *The Thousand Character Classic* (千字文), extended with a small side feature for bookmarking notable GitHub repositories.

## Language

**收藏 (Favorite)**:
A GitHub repository the user has chosen to keep in their "GitHub 精品珍藏" collection. Identified by its repo identifier; also carries the last successfully fetched snapshot of its data, shown as a fallback when a live refresh fails.
_Avoid_: 珍藏项, bookmark (the page title "GitHub 精品珍藏" is branding only — the underlying concept is a favorite).

**仓库标识 (Repo Identifier)**:
The canonical `owner/repo` string that identifies a favorited repository, normalized from either a bare `owner/repo` string or a full GitHub URL the user entered.
_Avoid_: repo name, repo id.
