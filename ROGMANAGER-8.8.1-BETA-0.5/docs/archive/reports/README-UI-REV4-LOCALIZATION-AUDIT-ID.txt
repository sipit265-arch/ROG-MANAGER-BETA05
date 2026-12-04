ROG MANAGER UI REV4 - LOCALIZATION AUDIT (SOURCE ONLY)

Basis: uploaded UI REV3 source.
Changes: added centralized UiLocalization phrase catalog with Indonesian/English direction; routed common TextView labels, action buttons, toast and generic dialog text through localization; translated dynamic ROG/Fast Charging status blocks where rendered; localized battery monitor notification and idle-drain alert; localized FPS channel title.

No Gradle task, APK build, module repack, installation, or runtime device test was performed.

Important limitation: this is phrase-catalog localization, not a formal Android resource-based locale implementation. Backend-provided arbitrary/free-form text, vendor-specific status strings, and any UI string not routed through the catalog may remain in its source language. A final 100% guarantee requires runtime walkthrough in both languages and inventory of all dynamic backend responses.
