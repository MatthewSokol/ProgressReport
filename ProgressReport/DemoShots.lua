-- Dev only: /progress demo shots hides the DEMO markers for listing screenshots. Loaded from the TOC's
-- #@do-not-package@ block, so packaged builds don't have it (package.ps1 and .pkgmeta leave it out, and
-- tools/verify-zip.ps1 fails if it ships). Players never see a demo without its marker.
local _, ns = ...

function ns.DemoShotsToggle()
  ns.demoShots = not ns.demoShots
  ns.ShowDemoMarks()
  ns.Print("screenshot mode %s", ns.demoShots and "on: DEMO markers hidden." or "off: DEMO markers back.")
end
