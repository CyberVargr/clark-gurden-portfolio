[CmdletBinding()]
param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$PublicationReady,
    [string]$PythonExecutable = 'python'
)

$ErrorActionPreference = 'Stop'
$indexPath = Join-Path $ProjectRoot 'index.html'
$stylesPath = Join-Path $ProjectRoot 'styles.css'
$ledgerPath = Join-Path $ProjectRoot 'CONTENT_DECISION_LEDGER.md'
$chatgptReviewPath = Join-Path $ProjectRoot 'CHATGPT_REVIEW.md'
$failures = [System.Collections.Generic.List[string]]::new()

if (-not (Test-Path -LiteralPath $indexPath)) {
    throw "index.html was not found under $ProjectRoot"
}

$html = Get-Content -Raw -LiteralPath $indexPath
$styles = if (Test-Path -LiteralPath $stylesPath) { Get-Content -Raw -LiteralPath $stylesPath } else { '' }
$ledger = if (Test-Path -LiteralPath $ledgerPath) { Get-Content -Raw -LiteralPath $ledgerPath } else { '' }
$chatgptReview = if (Test-Path -LiteralPath $chatgptReviewPath) { Get-Content -Raw -LiteralPath $chatgptReviewPath } else { '' }

function Assert-Check {
    param(
        [bool]$Condition,
        [string]$Success,
        [string]$Failure
    )

    if ($Condition) {
        Write-Host "PASS  $Success" -ForegroundColor Green
    }
    else {
        Write-Host "FAIL  $Failure" -ForegroundColor Red
        $failures.Add($Failure)
    }
}

Write-Host "Clark Gurden portfolio validation`n"

$canonicalPortfolioUrl = 'https://cybervargr.github.io/clark-gurden-portfolio/'
$expectedTitle = 'Clark Gurden | Senior Technology & Brand Copywriter'
$expectedDescription = 'Senior technology and brand copywriter portfolio covering website content architecture, on-page SEO, brand voice, message hierarchy, and global product launch copy.'
$expectedOgDescription = 'Website content strategy, brand voice, message hierarchy, and global launch copy across technology and hardware.'
$expectedHeroIntro = 'Turns complex products into clear website stories through content architecture, brand voice, message hierarchy, and global launch copy.'
$expectedWorkSupport = 'Across category entry, portfolio architecture, launch messaging, claims substantiation, partner and sales-facing documentation, and brand worldbuilding, each example shows the problem, decision, ownership boundary, and public evidence.'
$expectedAboutHeading = 'Senior product marketing across gaming, consumer, and commercial hardware.'
$expectedAboutFirst = 'Clark Gurden spent 10+ years at Acer headquarters in Taiwan, from April 2016 to July 2026, shaping global product marketing across Predator, Acer Nitro, AI PCs, and commercial hardware.'
$expectedAboutSecond = 'His work spans portfolio differentiation, launch messaging systems, information architecture, claims substantiation and specification verification, brand worldbuilding, and partner and sales-facing documentation across laptops, desktops, handhelds, monitors, peripherals, audio, connected devices, AI PCs, and gaming furniture.'
$expectedAboutRegional = 'He is based in Michigan, is a native English speaker, and has worked across EMEA, Pan America, and Pan Asia Pacific.'

Assert-Check ($html.Contains("<title>$expectedTitle</title>") -and $html.Contains("<meta property=`"og:title`" content=`"$expectedTitle`">")) 'Page and Open Graph titles use the approved senior positioning' 'Page or Open Graph title is missing the approved senior positioning'
Assert-Check ($html.Contains("<meta name=`"description`" content=`"$expectedDescription`">")) 'Meta description uses the approved senior positioning' 'Meta description is missing or altered'
Assert-Check ($html.Contains("<meta property=`"og:description`" content=`"$expectedOgDescription`">")) 'Open Graph description uses the approved senior positioning' 'Open Graph description is missing or altered'
Assert-Check ($html.Contains('<meta property="og:image:alt" content="Clark Gurden portfolio: brand copywriting, website content strategy, and global launch copy.">')) 'Open Graph image has the approved audience-neutral alt text' 'Open Graph image alt text is missing or differs from the approved preview'
Assert-Check ($html.Contains('<p class="hero-role">Senior Technology &amp;<br>Brand Copywriter</p>')) 'Hero role uses the approved senior positioning' 'Hero role is missing or altered'
Assert-Check ($html.Contains('<p class="hero-domain"><span>Website Content Architecture</span><span>Brand Voice &amp; Message Hierarchy</span><span>Global Launch Copy</span></p>')) 'Hero domains use the approved three-part scope' 'Hero domains are missing or altered'
Assert-Check ($html.Contains($expectedHeroIntro)) 'Hero introduction uses the approved senior scope' 'Hero introduction is missing or altered'
Assert-Check ($html.Contains($expectedWorkSupport)) 'Selected Work support line uses the approved scope' 'Selected Work support line is missing or altered'
Assert-Check ($html.Contains("<h2>$expectedAboutHeading</h2>") -and $html.Contains($expectedAboutFirst) -and $html.Contains($expectedAboutSecond) -and $html.Contains($expectedAboutRegional)) 'About positioning is complete and exact' 'About heading or approved positioning paragraphs are missing or altered'
Assert-Check ($html.Contains('<div><strong>3 Acer regions</strong><span>EMEA · Pan America · Pan Asia Pacific</span></div>')) 'Hero proof uses Acer official regional terminology' 'Hero proof does not use the approved three-region terminology'
$obsoleteRegionalPattern = '(?i)\bPan-America\b|\bAPAC\b|\bPAP\b'
Assert-Check ($html -notmatch $obsoleteRegionalPattern) 'Public regional terminology is canonical' 'Obsolete Pan-America, APAC, or PAP terminology remains in public copy'
$regionalLedgerBoundary = $ledger.Contains("Acer's official public operating-region names are EMEA, Pan America, and Pan Asia Pacific.") -and
    $ledger.Contains('Pan America as covering North and Latin America') -and
    $ledger.Contains('does not claim regional organization ownership, distributor or channel management, direct sales, country coverage, pipeline, revenue, or equal activity volume in every market')
Assert-Check $regionalLedgerBoundary 'Decision ledger preserves regional terminology and ownership boundaries' 'Decision ledger is missing the approved regional terminology or ownership boundary'
Assert-Check ($html.Contains('<link rel="stylesheet" href="styles.css?v=20261102">')) 'Stylesheet uses the current cache key' 'Stylesheet cache key is missing or altered'
Assert-Check ($chatgptReview.Contains('Clark_Gurden_Resume_2026.pdf') -and -not $chatgptReview.Contains('Clark_Gurden_Resume_2026.docx')) 'Review brief names the current public resume PDF' 'Review brief still names an obsolete resume file'
$furnitureImageRule = [regex]::Match($styles, '\.furniture-gallery\s+img\s*\{(?<declarations>[^}]*)\}', 'IgnoreCase')
$wallpaperImageRule = [regex]::Match($styles, '\.wallpaper-proof-gallery\s+img\s*\{(?<declarations>[^}]*)\}', 'IgnoreCase')
$furnitureImageRuleSafe = $furnitureImageRule.Success -and
    $furnitureImageRule.Groups['declarations'].Value -match 'width\s*:\s*100%' -and
    $furnitureImageRule.Groups['declarations'].Value -match 'height\s*:\s*auto' -and
    $furnitureImageRule.Groups['declarations'].Value -match 'object-fit\s*:\s*contain' -and
    $furnitureImageRule.Groups['declarations'].Value -notmatch 'aspect-ratio\s*:\s*auto'
$wallpaperImageRuleSafe = $wallpaperImageRule.Success -and
    $wallpaperImageRule.Groups['declarations'].Value -match 'width\s*:\s*100%' -and
    $wallpaperImageRule.Groups['declarations'].Value -match 'height\s*:\s*auto' -and
    $wallpaperImageRule.Groups['declarations'].Value -match 'object-fit\s*:\s*contain' -and
    $wallpaperImageRule.Groups['declarations'].Value -notmatch 'aspect-ratio\s*:\s*auto'
Assert-Check $furnitureImageRuleSafe 'Furniture images retain natural sizing without an aspect-ratio override' 'Furniture image sizing rule is missing, altered, or still forces aspect-ratio:auto'
Assert-Check $wallpaperImageRuleSafe 'Wallpaper images retain natural sizing without an aspect-ratio override' 'Wallpaper image sizing rule is missing, altered, or still forces aspect-ratio:auto'
$max680Count = [regex]::Matches($styles, '@media\s*\(\s*max-width\s*:\s*680px\s*\)', 'IgnoreCase').Count
$max900Count = [regex]::Matches($styles, '@media\s*\(\s*max-width\s*:\s*900px\s*\)', 'IgnoreCase').Count
$mobileTargetsPresent = $styles.Contains('.wordmark{width:44px;height:44px}') -and
    $styles.Contains('.nav-toggle{display:inline-flex;align-items:center;min-height:44px}') -and
    $styles.Contains('.site-nav a{display:inline-flex;align-items:center;min-height:44px}') -and
    $styles.Contains('.actions .text-link{display:inline-flex;align-items:center;justify-content:center;min-height:44px;text-align:center;padding:.6rem}')
Assert-Check ($max680Count -eq 1) 'Responsive CSS retains one consolidated max-width 680px block' 'Responsive CSS must contain exactly one max-width 680px block'
Assert-Check ($max900Count -eq 1) 'Responsive CSS retains one consolidated max-width 900px block' 'Responsive CSS must contain exactly one max-width 900px block'
Assert-Check $mobileTargetsPresent 'Mobile header, navigation, and action links enforce 44px targets' 'Mobile wordmark, menu, navigation, or action-link target rules are missing or altered'
$orionLinkTargetsPresent = $styles.Contains('.architecture-row .text-link{display:inline-flex;align-items:center;min-height:44px;max-width:100%}')
Assert-Check $orionLinkTargetsPresent 'Predator Orion matrix link enforces a 44px target' 'Predator Orion matrix link target rule is missing or altered'

$jsonLdMatch = [regex]::Match($html, '(?s)<script type="application/ld\+json">\s*(.*?)\s*</script>', 'IgnoreCase')
$jsonLdValid = $false
if ($jsonLdMatch.Success) {
    try {
        $jsonLd = $jsonLdMatch.Groups[1].Value | ConvertFrom-Json
        $requiredKnowledge = @('Portfolio Architecture', 'Information Architecture', 'Claims Substantiation')
        $jsonLdValid = $jsonLd.jobTitle -eq 'Senior Technology & Brand Copywriter' -and
            $jsonLd.url -eq $canonicalPortfolioUrl -and
            @($jsonLd.sameAs).Count -eq 1 -and
            $jsonLd.sameAs[0] -eq 'https://www.linkedin.com/in/clark-gurden' -and
            @($requiredKnowledge | Where-Object { $_ -notin @($jsonLd.knowsAbout) }).Count -eq 0
    }
    catch {
        $jsonLdValid = $false
    }
}
Assert-Check $jsonLdValid 'JSON-LD has the canonical URL, approved role, LinkedIn identity, and senior knowledge areas' 'JSON-LD is invalid or missing an approved identity field'

$visibleHtml = [regex]::Replace($html, '(?is)<(?:script|style)\b.*?</(?:script|style)>', ' ')
$visibleText = [System.Net.WebUtility]::HtmlDecode([regex]::Replace($visibleHtml, '<[^>]+>', ' '))
# Reader-facing copy includes HTML text, metadata, accessibility labels, and
# dynamic focus labels. Technical class names, IDs, URLs, and historical notes
# are deliberately excluded from this terminology boundary.
$readerAttributes = [regex]::Matches($html, '(?is)\b(?:content|alt|aria-label)="([^"]*)"') | ForEach-Object { $_.Groups[1].Value }
$scriptText = Get-Content -Raw -LiteralPath (Join-Path $ProjectRoot 'script.js')
Assert-Check ($html.Contains('<script src="script.js?v=20261018"></script>')) 'Focus script uses the current cache version' 'Focus script cache version is stale'
$focusLabelBlock = [regex]::Match($scriptText, '(?s)const focusLabels = \{(.*?)\};')
$readerCopy = $visibleText + ' ' + ($readerAttributes -join ' ') + ' ' + $focusLabelBlock.Groups[1].Value
Assert-Check ($readerCopy -notmatch '(?i)\bexperience\b') 'Reader-facing website copy uses concrete wording instead of experience' 'The removed generic term remains in website prose or metadata'
Assert-Check ($readerCopy -notmatch '(?i)\benablement\b|\bgovernance\b') 'Reader-visible copy and metadata avoid removed capability claims' 'Removed capability terminology remains in reader-visible copy or metadata'
Assert-Check ($html.Contains('<p class="eyebrow">Available for U.S. remote roles. Authorized to work in the U.S.</p>')) 'Hero contains the exact availability and authorization line' 'Hero availability or authorization wording is missing or altered'
Assert-Check ($html -match '(?s)Greater Lansing area, Michigan · Global scope</p>\s*<p class="eyebrow">Available for U.S. remote roles\. Authorized to work in the U\.S\.</p>') 'Availability follows the location immediately' 'Availability is outside its approved hero position'
Assert-Check ($html.Contains('<h3>Technical Product-Sheet Documentation</h3>') -and $html.Contains('<h3>Human review at scale</h3>')) 'Approved documentation and human-review headings exist' 'Approved documentation or human-review heading is missing'
Assert-Check ($html.Contains('<li>Claims substantiation</li>') -and $html.Contains('<li>Partner and tender documentation</li>')) 'Capability labels describe substantiation and documentation' 'Approved capability labels are missing'
Assert-Check ($html.Contains('verified claims and disclaimers') -and -not $html.Contains('governed claims and disclaimers')) 'Case copy explicitly uses verified claims and disclaimers' 'Case copy reverted to governed claims or lost the approved phrase'
Assert-Check ($html.Contains('href="downloads/Clark_Gurden_Resume_2026.pdf?v=20261019" download="Clark_Gurden_Resume_2026.pdf"')) 'Resume link and saved filename match the approved replacement' 'Resume link, version, or download filename is stale'
Assert-Check ($html -notmatch '(?i)corrected') 'Public version strings omit the obsolete correction label' 'Obsolete correction label remains in public HTML'

$bareCanonicalPattern = '(?i)(?<!Acer )\b(?:Nitro Blaze Link|Nitro 70)\b|\bNitro V laptop line\b|(?<!Predator )\b(?:Helios 18 AI|Triton 14 AI|Helios Neo|Triton Neo|Orion 7000|Thronos Air|Rift 371|Gaming Desk)\b|(?<!Predator )(?<!Acer Nitro )\bCycloneX 360\b'
Assert-Check ($visibleText -notmatch $bareCanonicalPattern) 'Visible product and model references use complete canonical names' 'Visible copy contains a shortened product or model name'
$bareAcerNitroBrandPattern = '(?i)(?<!Acer )\bNitro\b'
Assert-Check ($visibleText -notmatch $bareAcerNitroBrandPattern) 'Visible brand references use Acer Nitro in full' 'Visible copy contains a bare Nitro brand reference'
$maintenanceCanonicalPattern = '(?i)(?<!Acer )\b(?:Nitro Blaze Link|Nitro 17|Nitro V 15|Nitro 70)\b|(?<!Predator )\b(?:Helios 18 AI|Triton 14 AI|Helios Neo|Triton Neo|Orion 7000|Thronos Air|Rift 371|Gaming Desk)\b|(?<!Predator )(?<!Acer Nitro )\bCycloneX 360\b'
Assert-Check (
    $ledger.Contains('Acer Nitro 17 and Acer Nitro V 15') -and
    $chatgptReview.Contains('Predator Thronos, Predator Thronos Air, Predator Rift 371, and Predator Gaming Desk') -and
    $ledger -notmatch $maintenanceCanonicalPattern -and
    $chatgptReview -notmatch $maintenanceCanonicalPattern
) 'Maintenance surfaces use complete canonical product names' 'CONTENT_DECISION_LEDGER.md or CHATGPT_REVIEW.md contains a shortened audited product name'
$canonicalLinkLabels = @(
    'View Live Page: Predator Atlas 8',
    'View Live Page: Predator Gaming Technology Hub',
    'View Live Page: Acer Nitro Blaze Link',
    'View Live Page: Predator Helios 18 AI',
    'View Live Page: Predator Triton 14 AI',
    'Official April 2023 announcement for Predator Orion X',
    'View the Predator XB273K 3D family page',
    'View the Predator X34 F1 family page',
    'View Live Page: Predator Thronos Air',
    'View Live Page: Predator Rift 371',
    'View Live Page: Predator Gaming Desk'
)
foreach ($canonicalLinkLabel in $canonicalLinkLabels) {
    Assert-Check ($visibleText.Contains($canonicalLinkLabel)) "Canonical link label exists: $canonicalLinkLabel" "Canonical link label is missing: $canonicalLinkLabel"
}

$localReferences = [regex]::Matches($html, '(?:src|href)="((?!https?:|mailto:|#)[^"]+)"') |
    ForEach-Object { $_.Groups[1].Value } |
    Sort-Object -Unique

foreach ($reference in $localReferences) {
    $decodedReference = [System.Uri]::UnescapeDataString(($reference -split '[?#]', 2)[0])
    $target = Join-Path $ProjectRoot ($decodedReference -replace '/', [System.IO.Path]::DirectorySeparatorChar)
    Assert-Check (Test-Path -LiteralPath $target) "Local reference exists: $reference" "Missing local reference: $reference"
}

$images = [regex]::Matches($html, '<img\b[^>]*>', 'IgnoreCase')
$imagesWithoutAlt = @($images | Where-Object { $_.Value -notmatch '\balt="[^"]+"' })
Assert-Check ($imagesWithoutAlt.Count -eq 0) 'Every image has non-empty alt text' "$($imagesWithoutAlt.Count) image(s) are missing alt text"

$grapheneImage = '<img class="graphene-module" src="assets/graphene-tim.jpg" alt="Graphene TIM technology module" width="510" height="447" loading="lazy">'
$grapheneClassCount = [regex]::Matches($html, 'class="graphene-module"', 'IgnoreCase').Count
$supportingModulesKeepCover = $styles.Contains('.tech-visuals>div img{width:100%;aspect-ratio:1/1.05;object-fit:cover;object-position:top}')
$grapheneGetsIndividualContain = $styles.Contains('.tech-visuals>div img.graphene-module{object-fit:contain;background:#000}')
Assert-Check ($html.Contains($grapheneImage) -and $grapheneClassCount -eq 1) 'Graphene TIM keeps its source asset, dimensions, loading, alt text, and unique individual class' 'Graphene TIM evidence markup is missing, altered, or its individual class is not unique'
Assert-Check ($supportingModulesKeepCover -and $grapheneGetsIndividualContain) 'Only Graphene TIM is contained; the other supporting modules retain editorial cover frames' 'Technology Hub supporting-image crop rules are missing, blanket-altered, or no longer protect Graphene TIM'
$hubCaseOrder = $html.IndexOf('id="technology-hub"') -lt $html.IndexOf('id="atlas"')
Assert-Check $hubCaseOrder 'Technology Hub leads the portfolio before Predator Atlas 8' 'Technology Hub must precede Predator Atlas 8'
Assert-Check ($html -match '<article class="case tech-hub" id="technology-hub" data-focus-section data-focus="strategy creative">' -and $html.Contains('01 · Flagship case · Content architecture') -and $html.Contains('02 · Handheld gaming · Computex 2026')) 'Hub numbering and creative-route visibility match the approved order' 'Hub/Atlas numbering or creative-route visibility is incorrect'
$technologyHubSearchSentence = "Clark wrote and organized pillar pages for gaming categories and product families, linking them in the copy so readers could move from an overview to a specific product."
$technologyHubMatch = [regex]::Match($html, '(?s)<article\b[^>]*class="case tech-hub"[^>]*id="technology-hub"[^>]*>.*?</article>', 'IgnoreCase')
Assert-Check ($technologyHubMatch.Success -and $technologyHubMatch.Value.Contains($technologyHubSearchSentence) -and $technologyHubMatch.Value.Contains("He used Semrush to track competitor visibility for priority terms and revise headings, keywords, and FAQs. He used AI tools and prompts he built to draft answer-first FAQs, then checked claims against source material.")) 'Technology Hub includes the approved pillar-page, Semrush, and FAQ wording' 'Technology Hub SEO wording is missing or altered'

$externalTargets = [regex]::Matches($html, '<a\b[^>]*target="_blank"[^>]*>', 'IgnoreCase')
$unsafeTargets = @($externalTargets | Where-Object { $_.Value -notmatch 'rel="noopener noreferrer"' })
Assert-Check ($unsafeTargets.Count -eq 0) 'Every new-tab link uses noopener noreferrer' "$($unsafeTargets.Count) new-tab link(s) are missing safe rel attributes"

Assert-Check ($html -match 'Gaming furniture & lifestyle hardware') 'Gaming Furniture is listed in Selected Work' 'Gaming Furniture is not listed in Selected Work'

$furnitureMatch = [regex]::Match($html, '(?s)<article class="case furniture".*?</article>')
Assert-Check ($furnitureMatch.Success) 'Furniture case article exists' 'Furniture case article was not found'
if ($furnitureMatch.Success) {
    Assert-Check ($furnitureMatch.Value -notmatch 'Blaze Link') 'Blaze Link is outside the furniture case' 'Blaze Link appears inside the furniture case'
    $furnitureImages = [regex]::Matches($furnitureMatch.Value, '<img\b[^>]*>', 'IgnoreCase')
    $dimensionedFurnitureImages = @($furnitureImages | Where-Object {
        $_.Value -match '\bwidth="\d+"' -and $_.Value -match '\bheight="\d+"'
    })
    Assert-Check ($furnitureImages.Count -eq 3 -and $dimensionedFurnitureImages.Count -eq 3) 'Furniture images preserve explicit width and height attributes' 'Furniture images must remain exactly three images with explicit width and height attributes'
}

$worldbuildingSectionMatch = [regex]::Match($html, '(?s)<section\b[^>]*id="brand-worldbuilding"[^>]*>.*?</section>', 'IgnoreCase')
Assert-Check ($worldbuildingSectionMatch.Success) 'Brand Worldbuilding & Creative Direction module exists' 'Brand Worldbuilding & Creative Direction module is missing'
if ($worldbuildingSectionMatch.Success) {
    $worldbuildingHtml = $worldbuildingSectionMatch.Value
    $wallpaperFigures = [regex]::Matches($worldbuildingHtml, '<figure\b[^>]*>.*?</figure>', 'IgnoreCase, Singleline')
    $wallpaperImages = [regex]::Matches($worldbuildingHtml, '<img\b[^>]*>', 'IgnoreCase')
    $wallpaperCaptions = @([regex]::Matches($worldbuildingHtml, '<figcaption>([^<]+)</figcaption>', 'IgnoreCase') | ForEach-Object { $_.Groups[1].Value })
    $wallpaperScope = "For Night City Merc and The New Evolution, Clark selected the commissioned artists, set the creative vision, and guided each work through briefs, iterative input, and final creative selection. A colleague managed agency and direct-artist coordination; the commissioned artists created the finished artwork. The social media team handled announcement and publication."
    $wallpaperPageUrl = 'https://www.acer.com/us-en/predator/gaming-wallpaper'
    $wallpaperImageSources = @($wallpaperImages | ForEach-Object {
        $sourceMatch = [regex]::Match($_.Value, '\bsrc="([^"]+)"', 'IgnoreCase')
        if ($sourceMatch.Success) { $sourceMatch.Groups[1].Value }
    })

    Assert-Check ($worldbuildingHtml -match 'aria-labelledby="brand-worldbuilding-title"' -and $worldbuildingHtml.Contains('<h3 id="brand-worldbuilding-title">Building Predator beyond product specifications.</h3>')) 'Worldbuilding heading and accessible label are complete' 'Worldbuilding heading or accessible label is missing'
    Assert-Check ($worldbuildingHtml.Contains('Brand worldbuilding &amp; creative direction · 2018 to 2023')) 'Worldbuilding eyebrow is exact' 'Worldbuilding eyebrow is missing or altered'
    Assert-Check ($worldbuildingHtml.Contains("Across Predatorverse, Summon Your Strength, and Predator’s gaming-wallpaper program, Clark translated hardware technologies into coherent brand worlds and guided upstream narrative and creative direction before specialist production.")) 'Worldbuilding lead is exact' 'Worldbuilding lead is missing or altered'
    Assert-Check ($worldbuildingHtml.Contains('<h4>Predatorverse narrative system</h4>')) '2018 Predatorverse subsection exists' '2018 Predatorverse subsection is missing'
    Assert-Check ($worldbuildingHtml.Contains('Within Acer, Clark originated and wrote the early Predatorverse source narrative: the campaign backstory; product- and character-inspired hero-card content; character and world names; weapons and abilities; and the technology connections that made the system coherent. External writers, artists, and agencies adapted those materials into the final graphic novels, campaign films, and visual assets.')) '2018 Predatorverse role boundary is exact' '2018 Predatorverse role boundary is missing or altered'
    Assert-Check ($worldbuildingHtml.Contains('Vanquish Media Group produced the documented 2018 public campaign assets.')) '2018 Vanquish production boundary is explicit' '2018 Vanquish production boundary is missing'
    Assert-Check ($worldbuildingHtml.Contains('<h4>Summon Your Strength</h4>')) '2019 Summon Your Strength subsection exists' '2019 Summon Your Strength subsection is missing'
    Assert-Check ($worldbuildingHtml.Contains('For the 2019 evolution, Clark originated the tribe-led strategic direction and contributed substantial on-video text and story-continuity language. The finished Acer and We Are Social campaign received an iF DESIGN AWARD in 2020.')) '2019 role and campaign-award boundary are exact' '2019 role or campaign-award boundary is missing or altered'

    $worldbuildingUrls = @(
        'https://vanquishmediagroup.com/projects/acer-predator/',
        'https://www.behance.net/gallery/83405077/Summon-Your-Strenght-ACER-PREDATOR',
        'https://ifdesign.com/en/winner-ranking/project/predatorverse-2019-summon-your-strength/279455'
    )
    $worldbuildingSourcesMatch = [regex]::Match($worldbuildingHtml, '(?s)<div class="worldbuilding-sources"[^>]*>(.*?)</div>', 'IgnoreCase')
    $worldbuildingSourceHtml = if ($worldbuildingSourcesMatch.Success) { $worldbuildingSourcesMatch.Groups[1].Value } else { '' }
    $worldbuildingSourceAnchors = [regex]::Matches($worldbuildingSourceHtml, '<a\b[^>]*href="([^"]+)"[^>]*>.*?</a>', 'IgnoreCase, Singleline')
    $worldbuildingSourceHrefs = @($worldbuildingSourceAnchors | ForEach-Object { $_.Groups[1].Value })
    $worldbuildingSourceOrderExact = $worldbuildingSourceHrefs.Count -eq 3 -and (($worldbuildingSourceHrefs -join "`n") -eq ($worldbuildingUrls -join "`n"))
    Assert-Check $worldbuildingSourceOrderExact 'Worldbuilding sources are exactly Vanquish, Behance, and iF in chronological order' 'Worldbuilding source links are missing, extra, or out of chronological order'
    Assert-Check ($worldbuildingSourceHtml.Contains('>Behance 2019 production archive <span aria-hidden="true">↗</span></a>')) 'Behance source uses the approved visible label' 'Behance source label is missing or altered'
    Assert-Check ($worldbuildingSourceHtml.Contains('>iF DESIGN AWARD 2020 entry <span aria-hidden="true">↗</span></a>')) 'iF source uses the canonical visible label' 'iF source label is missing or noncanonical'
    Assert-Check ($worldbuildingSourceHtml -notmatch [regex]::Escape('https://shortyawards.com/12th/acer-predator-universe-2')) 'Shorty is absent from the public worldbuilding source block' 'Shorty must remain secondary ledger evidence, not a public worldbuilding source'
    $wallpaperProofIndex = $worldbuildingHtml.IndexOf('<div class="wallpaper-proof-header wallpaper-proof-2023">')
    $earlyWorldbuildingHtml = if ($wallpaperProofIndex -gt 0) { $worldbuildingHtml.Substring(0, $wallpaperProofIndex) } else { $worldbuildingHtml }
    Assert-Check ($earlyWorldbuildingHtml -notmatch '(?i)<(?:img|picture|video|iframe|embed|object)\b') '2018 and 2019 worldbuilding proof remains text-only' '2018 or 2019 worldbuilding proof contains prohibited embedded media'

    Assert-Check ($worldbuildingHtml.Contains('<h4>Predator Gaming Wallpapers</h4>')) '2023 wallpaper subsection exists' '2023 wallpaper subsection is missing'
    Assert-Check ($worldbuildingHtml.Contains("In 2023, Clark helped launch Predator’s first dedicated gaming-wallpaper destination with internal design, brand, web, and social media teams.")) 'Wallpaper proof lead is exact' 'Wallpaper proof lead is missing or altered'
    Assert-Check ($worldbuildingHtml.Contains($wallpaperScope)) 'Wallpaper proof scope is exact' 'Wallpaper proof scope is missing or altered'
    Assert-Check ($wallpaperFigures.Count -eq 2 -and $wallpaperImages.Count -eq 2) 'Wallpaper proof contains exactly two figures and images' 'Wallpaper proof must contain exactly two figures and two images'
    Assert-Check ($wallpaperCaptions.Count -eq 2 -and $wallpaperCaptions[0] -eq 'Night City Merc' -and $wallpaperCaptions[1] -eq 'The New Evolution') 'Wallpaper proof captions use the exact two work titles' 'Wallpaper proof captions must be exactly Night City Merc and The New Evolution'
    Assert-Check ($wallpaperImageSources.Count -eq 2 -and $wallpaperImageSources[0] -eq 'assets/predator-wallpaper-night-city-merc.jpg' -and $wallpaperImageSources[1] -eq 'assets/predator-wallpaper-the-new-evolution.jpg') 'Wallpaper proof uses the exact review-scale assets' 'Wallpaper proof image sources are missing, reordered, or substituted'

    $completeWallpaperImages = @($wallpaperImages | Where-Object {
        $_.Value -match '\bwidth="1600"' -and
        $_.Value -match '\bheight="900"' -and
        $_.Value -match '\bloading="lazy"' -and
        $_.Value -match '\balt="[^"]+"'
    })
    Assert-Check ($completeWallpaperImages.Count -eq 2) 'Wallpaper images preserve dimensions, lazy loading, and descriptive alt text' 'Wallpaper images must use 1600x900 dimensions, lazy loading, and non-empty alt text'
    Assert-Check ($worldbuildingHtml.Contains("href=`"$wallpaperPageUrl`"") -and $worldbuildingHtml.Contains("View both works on Acer’s official Predator Gaming Wallpapers page")) 'Wallpaper proof uses the exact official page link and CTA' 'Wallpaper proof official page link or CTA is missing or altered'

    $furnitureIndex = $html.IndexOf('id="furniture"')
    $worldbuildingIndex = $html.IndexOf('id="brand-worldbuilding"')
    $enablementIndex = $html.IndexOf('id="product-sheet-enablement"')
    Assert-Check ($furnitureIndex -ge 0 -and $furnitureIndex -lt $worldbuildingIndex -and $worldbuildingIndex -lt $enablementIndex) 'Worldbuilding module sits after Furniture and before Product-Sheet Documentation' 'Worldbuilding module is outside the approved case-order position'

    $wallpaperPlaceholderPattern = '(?i)\b(?:tbd|placeholder|coming soon|to be confirmed|pending confirmation|artist name)\b'
    $worldbuildingForbiddenClaimPattern = '(?is)Clark.{0,100}\b(?:created|designed|illustrated)\b.{0,60}\b(?:art|artwork|wallpaper|character|visual)|Clark.{0,100}\bmanaged\b.{0,60}\b(?:agency|artist)|Clark.{0,100}\b(?:built|designed|coded)\b.{0,60}\b(?:page|site|destination)|Clark.{0,100}\b(?:announced|published|produced)\b|Clark.{0,100}\b(?:handled|owned|led)\b.{0,60}\b(?:announcement|publication|final campaign)|Clark.{0,100}\b(?:authored|wrote)\b.{0,40}\bgraphic novel|Clark.{0,100}\b(?:won|winner|award)\b|\b(?:sole|solely)\b.{0,40}\b(?:owned|ownership|program|campaign)\b|\bShorty\s+(?:win|winner)\b|\b(?:Horizon Zero Dawn|workplace grievance|voice acting|GPC)\b|\bAI\b|\b(?:sales|revenue|audience metrics)\b'
    Assert-Check ($worldbuildingHtml -notmatch $wallpaperPlaceholderPattern) 'Worldbuilding module contains no placeholder text' 'Worldbuilding module contains placeholder text'
    Assert-Check ($worldbuildingHtml -notmatch $worldbuildingForbiddenClaimPattern) 'Worldbuilding module contains no forbidden ownership, production, award, or outcome claim' 'Worldbuilding module contains a forbidden ownership, production, authorship, award, outcome, or excluded-context claim'
}

$systemsSectionMatch = [regex]::Match($html, '(?s)<section\b[^>]*id="systems"[^>]*>.*?</section>', 'IgnoreCase')
Assert-Check ($systemsSectionMatch.Success) 'Systems & Scale section exists' 'Systems & Scale section is missing'
if ($systemsSectionMatch.Success) {
    $systemsHtml = $systemsSectionMatch.Value
    $damCardCopy = 'Clear source content, translation partnerships, and review loops supported regional adaptation. Enterprise DAM/CMS publishing, asset replacement, version management, and obsolete-file removal kept current approved launch materials organized and easier for teams in all three Acer regions (EMEA, Pan America, and Pan Asia Pacific) to locate when needed.'
    $damCardExact = "<article><strong>3 regions</strong><h3>Structured handoff and QA</h3><p>$damCardCopy</p></article>"
    Assert-Check ($systemsHtml.Contains($damCardExact)) 'Structured handoff card uses the approved enterprise DAM/CMS workflow' 'Structured handoff card is missing or differs from the approved enterprise DAM/CMS wording'
    $damForbiddenPattern = '(?i)\b(?:Adobe|AEM|email marketing|regional approval authority|managed all assets|final asset creation|created final assets|regional change notices?|regional asset-update notifications?|regional asset-update emails?)\b|\bre-announc(?:e|ed|ing)\s+(?:DAM|CMS|content-management)\s+changes?\b|\b(?:owned|administered|implemented)\s+(?:the\s+)?(?:enterprise\s+)?(?:DAM|CMS|platform)\b|\b(?:ranking|traffic|conversion|efficiency)\s+(?:increase|improvement|gain|metric|result)s?\b'
    Assert-Check ($damCardExact -notmatch $damForbiddenPattern -and $systemsHtml -notmatch $damForbiddenPattern) 'Systems & Scale avoids unsupported DAM platform, authority, creation, count, and outcome claims' 'Systems & Scale contains an unsupported DAM platform, authority, asset-creation, stakeholder-count, or outcome claim'
    $damLedgerBoundaryPresent = $ledger.Contains('designers supplied launch images/assets') -and
        $ledger.Contains('publishing current assets to an enterprise DAM/CMS, unpublishing obsolete files') -and
        $ledger.Contains('Clark did not notify or re-announce DAM/CMS asset changes to regional teams') -and
        $ledger.Contains('These communications were not part of DAM/CMS change management and must remain internal-only') -and
        $ledger.Contains('The exact platform remains unverified')
    Assert-Check $damLedgerBoundaryPresent 'Decision ledger preserves the user-attested DAM/CMS workflow boundary' 'Decision ledger is missing the approved DAM/CMS workflow or platform boundary'
    $launchCommunicationBody = 'Across verified appearances in 2018, 2019, 2020, 2021, 2022, 2023, and 2024, Clark presented Predator and Acer gaming product stories at global launch events and in official Predator Gaming videos, translating complex hardware into clear, audience-ready messaging.'
    Assert-Check ($systemsHtml.Contains('Global launch communication') -and $systemsHtml.Contains('<strong>Representing Predator on the Global Stage</strong>')) 'Global launch communication proof is present in Systems & Scale' 'Global launch communication label or heading is missing'
    Assert-Check ($systemsHtml.Contains($launchCommunicationBody)) 'Global launch communication boundary is exact' 'Global launch communication boundary is missing or altered'
    $launchCommunicationMatch = [regex]::Match($systemsHtml, '(?s)<div class="launch-communication">.*?</div>\s*</div>')
    $launchCommunicationHtml = $launchCommunicationMatch.Value
    $launchLinksMatch = [regex]::Match($launchCommunicationHtml, '(?s)<div class="launch-communication-links">(.*?)</div>', 'IgnoreCase')
    $launchLinksHtml = if ($launchLinksMatch.Success) { $launchLinksMatch.Groups[1].Value } else { '' }
    $launchAnchors = [regex]::Matches($launchLinksHtml, '<a\b[^>]*href="([^"]+)"[^>]*>(.*?)</a>', 'IgnoreCase, Singleline')
    $launchHrefs = @($launchAnchors | ForEach-Object { $_.Groups[1].Value })
    $expectedLaunchHrefs = @(
        'https://www.youtube.com/watch?v=2JW5_TxHyeY&amp;t=1985s',
        'https://www.youtube.com/watch?v=_InEZv5HRA8&amp;t=2150s',
        'https://www.youtube.com/watch?v=g76MVVTQyrc&amp;t=32s'
    )
    $launchLinkOrderExact = $launchHrefs.Count -eq 3 -and (($launchHrefs -join "`n") -eq ($expectedLaunchHrefs -join "`n"))
    Assert-Check $launchLinkOrderExact 'Global launch evidence is exactly the approved 2022, 2023, and 2024 official videos in order' 'Global launch evidence links are missing, extra, or out of order'
    $expectedLaunchLabels = @(
        '2022 next@acer introduction of Clark at approximately 33:10',
        '2023 next@acer presentation of Predator Orion X by Clark at approximately 35:50',
        'Clark Gurden name slate in the official Predator Gaming 2024 video at 00:35'
    )
    $launchLabels = @($launchAnchors | ForEach-Object {
        $labelWithoutArrow = [regex]::Replace($_.Groups[2].Value, '<span\b[^>]*aria-hidden="true"[^>]*>.*?</span>', '', 'IgnoreCase, Singleline')
        [System.Net.WebUtility]::HtmlDecode(([regex]::Replace($labelWithoutArrow, '<[^>]+>', ' '))).Trim()
    })
    $launchLabelsExact = $launchLabels.Count -eq 3 -and (($launchLabels -join "`n") -eq ($expectedLaunchLabels -join "`n"))
    Assert-Check $launchLabelsExact 'Global launch evidence uses the exact three visible labels' 'A global launch evidence label is missing, altered, or out of order'
    Assert-Check ($launchLinksHtml -notmatch [regex]::Escape('https://www.tech-critter.com/acer-energy-drink-predator-shot/')) 'Tech-Critter is absent from the visible launch links' 'Tech-Critter must remain internal corroboration and not appear in the public launch links'
    Assert-Check ($ledger.Contains('https://www.tech-critter.com/acer-energy-drink-predator-shot/')) 'Tech-Critter remains recorded as internal corroboration' 'The decision ledger no longer records the Tech-Critter corroboration'
    Assert-Check (@($launchAnchors | Where-Object { $_.Value -notmatch 'rel="noopener noreferrer"' }).Count -eq 0) 'All global launch evidence links use noopener noreferrer' 'A global launch evidence link is missing noopener noreferrer'
    Assert-Check ($launchCommunicationHtml -notmatch '(?i)<(?:img|figure|picture|video|iframe|embed|object)\b') 'Global launch communication remains link-only' 'Global launch communication contains prohibited media'
    $privateScreenshotPattern = '(?i)\bscreenshot\b|\.codex[\\/]|OneDrive[\\/](?:Pictures|Documents)|[A-Za-z]:\\Users\\'
    Assert-Check ($launchCommunicationHtml -notmatch $privateScreenshotPattern) 'Private screenshot filename and path are absent from public launch proof' 'Public launch proof exposes a private screenshot reference or local path'
    $launchForbiddenPattern = '(?i)\b(?:annual|annually|every[- ]year|consecutive|official spokesperson|sole keynote|sole event|equal CEO|audience metrics|voice acting|all gaming sections|FaZe partnership)\b|\b(?:launched|created|owned)\s+(?:the\s+)?Predator Shot\b|\bco[- ]?(?:hosted|keynoted)\b|\b(?:equal|shared)\s+(?:CEO\s+)?billing\b|\b(?:event|keynote|script|video|product|page)\s+(?:production\s+)?ownership\b|\b(?:script|video)\s+production\b|\b(?:wrote|authored|owned|prepared)\b[^.]{0,48}\b(?:event\s+scripts?|scripts?|CEO\s+dialogue)\b'
    Assert-Check ($launchCommunicationMatch.Success -and $launchCommunicationHtml -notmatch $launchForbiddenPattern) 'Global launch communication avoids unsupported title, year, ownership, billing, metric, and voice claims' 'Global launch communication contains an unsupported title, year, ownership, billing, metric, or voice claim'
}

Assert-Check ($html -match 'Gaming Portfolio Architecture') 'Gaming Portfolio Architecture section exists' 'Gaming Portfolio Architecture section is missing'
Assert-Check ($html.Contains('Contributions and deliverables varied by launch; each case identifies the relevant responsibilities and supporting evidence.')) 'Representative coverage scope is explicit' 'The global representative-work scope note is missing'

Assert-Check ($html -match 'id="product-sheet-enablement"') 'Technical Product-Sheet Documentation case exists' 'Technical Product-Sheet Documentation case is missing'
Assert-Check ($html -match [regex]::Escape("Representative reconstruction illustrating Clark’s technical product-sheet workflow. Created from public specifications; confidential Acer source material is not reproduced.")) 'Public reconstruction carries the approved confidentiality label' 'The approved reconstruction label is missing or altered'

$enablementSectionMatch = [regex]::Match($html, '(?s)<article\b[^>]*id="product-sheet-enablement"[^>]*>.*?</article>', 'IgnoreCase')
Assert-Check ($enablementSectionMatch.Success) 'Technical Product-Sheet Documentation section is structurally complete' 'Technical Product-Sheet Documentation section could not be parsed'
if ($enablementSectionMatch.Success) {
    $enablementHtml = $enablementSectionMatch.Value
    $officialProductUrl = 'https://www.acer.com/us-en/desktops-and-all-in-ones/veriton-all-in-ones/veriton-vero-6000-all-in-one'
    $officialSpecificationUrl = 'https://news.acer.com/acer-introduces-the-veriton-ra100-ai-mini-workstation-a-windows-11-copilot-pc-powered-by-amd-ryzen-ai-max-395-processors-for-advanced-ai-performance'
    $requiredPartnerRows = @(
        'Acer Veriton Vero 6000 All-in-One example',
        'VVZ6734G / VVZ6734GT business all-in-one; options vary by model and region.',
        'Up to Intel<sup>®</sup> Core<sup>™</sup> Ultra 9 processor 285; up to 64 GB dual-channel DDR5 memory.',
        'Intel vPro<sup>®</sup> platform, TPM 2.0, and Kensington Security Slot<sup>™</sup> support.',
        'Wi-Fi<sup>®</sup> 7, Bluetooth<sup>®</sup> 5.4 wireless technology, RJ-45, USB Type-C<sup>®</sup>, USB Type-A, HDMI, and DisplayPort<sup>™</sup>.',
        'Integrated 5 MP + IR webcam, adjustable display options, and VESA<sup>®</sup> mount support.',
        'Acer reports military-standard durability testing. Verify the test standard for the exact model and market.',
        "Acer’s January 2026 announcement lists EPEAT<sup>®</sup> Gold registration, TCO Certified, and ENERGY STAR<sup>®</sup> 9.0 certification; exact model-and-market eligibility requires registry validation."
    )
    foreach ($requiredPartnerRow in $requiredPartnerRows) {
        Assert-Check ($enablementHtml.Contains($requiredPartnerRow)) "Partner-governed reconstruction text exists: $requiredPartnerRow" "Partner-governed reconstruction text is missing or altered: $requiredPartnerRow"
    }
    $officialProductAnchor = "href=`"$officialProductUrl`" target=`"_blank`" rel=`"noopener noreferrer`""
    $officialSpecificationAnchor = "href=`"$officialSpecificationUrl`" target=`"_blank`" rel=`"noopener noreferrer`""
    Assert-Check ($enablementHtml.Contains($officialProductAnchor) -and $enablementHtml.Contains($officialSpecificationAnchor)) 'Both official Acer reconstruction sources are linked with safe external-link attributes' 'An official Acer reconstruction link, target, or rel attribute is missing'

    $requiredAttributions = @(
        'Intel, Intel Core, and Intel vPro are trademarks of Intel Corporation or its subsidiaries.',
        'Kensington Security Slot<sup>™</sup> is a trademark of ACCO Brands.',
        'The Bluetooth<sup>®</sup> word mark is a registered trademark owned by Bluetooth SIG, Inc.',
        'Wi-Fi<sup>®</sup> is a registered trademark of Wi-Fi Alliance.',
        'USB Type-C<sup>®</sup> is a registered trademark of USB Implementers Forum.',
        'VESA<sup>®</sup> is a registered trademark and DisplayPort<sup>™</sup> is a trademark of VESA.',
        'EPEAT<sup>®</sup> is a registered trademark of Global Electronics Council.',
        'ENERGY STAR<sup>®</sup> is a registered trademark of the U.S. Environmental Protection Agency.',
        'LinkedIn<sup>®</sup> is a registered trademark of LinkedIn Corporation and its affiliates.'
    )
    foreach ($requiredAttribution in $requiredAttributions) {
        Assert-Check ($enablementHtml.Contains($requiredAttribution)) "Partner attribution exists: $requiredAttribution" "Partner attribution is missing: $requiredAttribution"
    }

    $obsoletePartnerTerms = '(?i)\bIntel Core Ultra 9;|\bIntel vPro,|\bBluetooth 5\.4\b|\bRJ45\b|\bUSB-C\b|\bUSB-A\b|\bTCO,\b|\bENERGY STAR 9\.0 certifications\b|\bMIL-STD 810H testing\b'
    Assert-Check ($enablementHtml -notmatch $obsoletePartnerTerms) 'Obsolete partner naming is absent from the reconstruction' 'The reconstruction contains obsolete or noncanonical partner naming'
}

$footerNonAffiliation = 'Independent portfolio; not affiliated with or endorsed by Acer or any referenced company, platform, standards body, or certification program. All trademarks, service marks, certification marks, and trade names are the property of their respective owners.'
Assert-Check ($html.Contains($footerNonAffiliation)) 'Footer carries the approved trademark and non-affiliation notice' 'Footer trademark or non-affiliation notice is missing or altered'

$linkedInServiceAnchors = [regex]::Matches($html, 'href="https://www\.linkedin\.com/in/clark-gurden"[^>]*>LinkedIn<sup>®</sup>', 'IgnoreCase')
Assert-Check ($linkedInServiceAnchors.Count -eq 2) 'Both visible LinkedIn service links use the owner-preferred first-use mark' 'A visible LinkedIn service link is missing its owner-preferred mark'

$enablementStages = @(
    'Technical &amp; configuration inputs',
    'Reconciliation &amp; validation',
    'Structured product sheet',
    'Tender · partner · regional-sales · web · retail outputs'
)
foreach ($stage in $enablementStages) {
    Assert-Check ($html.Contains($stage)) "Enablement workflow stage exists: $stage" "Enablement workflow stage is missing: $stage"
}

$specificationFields = @(
    'Configuration',
    'Operating system',
    'Processor and memory',
    'Security',
    'Connectivity',
    'Commercial features',
    'Reliability',
    'Compliance',
    'Regional variation',
    'Claims and disclaimers'
)
foreach ($field in $specificationFields) {
    Assert-Check ($html -match ('<dt>{0}</dt>' -f [regex]::Escape($field))) "Reconstruction field exists: $field" "Reconstruction field is missing: $field"
}

$prohibitedB2BClaims = '(?i)enterprise data[- ]center marketing|account-based marketing|pipeline ownership|direct sales ownership|tender pricing|contract negotiation'
Assert-Check ($html -notmatch $prohibitedB2BClaims) 'No unsupported B2B ownership claim exists' 'Found a prohibited B2B ownership claim'

$laptopCase = [regex]::Match($html, '(?s)<article class="case-card" id="laptops">.*?</article>')
Assert-Check ($laptopCase.Success) 'Laptop evidence case exists' 'Laptop evidence case is missing'
if ($laptopCase.Success) {
    $laptopImages = [regex]::Matches($laptopCase.Value, '<img\b[^>]*src="([^"]+)"', 'IgnoreCase')
    $laptopSources = @($laptopImages | ForEach-Object { $_.Groups[1].Value })
    $principalLaptopEvidence = $laptopSources.Count -eq 2 -and
        $laptopSources -contains 'assets/predator-helios-18-ai.jpg' -and
        $laptopSources -contains 'assets/predator-triton-14-ai.jpg'
    Assert-Check $principalLaptopEvidence 'Laptop evidence remains limited to Predator Helios 18 AI and Predator Triton 14 AI' 'Laptop evidence must contain exactly Predator Helios 18 AI and Predator Triton 14 AI'
}

$writingSectionMatch = [regex]::Match($html, '(?s)<section\b[^>]*id="writing-proof"[^>]*>.*?</section>', 'IgnoreCase')
$writingSectionPresent = $writingSectionMatch.Success
Assert-Check $writingSectionPresent 'Selected Writing Voice is a complete section' 'Selected Writing Voice section is missing or structurally incomplete'

if ($writingSectionPresent) {
    $writingHtml = $writingSectionMatch.Value
    $writingCards = [regex]::Matches($writingHtml, '<article\b[^>]*class="[^"]*(?:writing-proof-card|display-writing-card)[^"]*"[^>]*>', 'IgnoreCase')
    $writingScopeSentence = 'Clark wrote these selected English passages. Product Management and technology partners supplied required specifications, claims, and partner language; specialist teams handled final visual design and page production.'
    $writingFixtures = @(
        @{
            Context = 'display-switching'
            Label = 'A feature with a brand voice'
            Model = 'Predator X34 OLED'
            Quote = '“KVM: YOUR DIGITAL SWITCHBLADE”'
            Explanation = 'Turns device switching into a concise cyberpunk metaphor; the supporting copy explains the practical benefit of the built-in KVM switch.'
            Url = 'https://www.acer.com/us-en/predator/monitors/x34-oled'
        },
        @{
            Context = 'display-panorama'
            Label = 'Panoramic immersion'
            Model = 'Predator Z57 MiniLED'
            Quote = '“INFINITE IMMERSION. ENDLESS EXPERIENCES”'
            Explanation = 'Frames a 57-inch, 32:9 display around cinematic scale, with resolution, MiniLED local dimming, and curvature supplying the technical proof.'
            Url = 'https://www.acer.com/us-en/predator/monitors/z57-miniled'
        },
        @{
            Context = 'display-oled-scale'
            Label = 'OLED at a larger scale'
            Model = 'Predator X39 OLED'
            Quote = '“REDEFINE YOUR REALITY IN 39 INCHES”'
            Explanation = 'Carries the shared brand language into a larger OLED format, anchoring the promise in screen size, contrast, and curved-screen immersion.'
            Url = 'https://www.acer.com/us-en/predator/monitors/x39-oled'
        },
        @{
            Context = 'lifestyle-system'
            Label = 'Lifestyle and system metaphor'
            Model = 'Predator Thronos Air'
            Quote = '“Take your place upon the throne.”'
            Explanation = 'Uses one governing metaphor to unify displays, enclosure, comfort, and the ritual of a complete gaming setup.'
            Url = 'https://www.acer.com/ph-en/predator/chairs/thronos/thronos-air'
        },
        @{
            Context = 'multi-audience-portability'
            Label = 'Multi-audience portable performance'
            Model = 'Predator Helios Neo 14'
            Quote = '“Make every environment your arena, every café a studio, and every space your domain.”'
            Explanation = 'Unifies professional, creator, and competitive-gaming use cases under one portable-performance narrative.'
            Url = 'https://www.acer.com/gb-en/predator/laptops/helios/helios-neo-14'
        },
        @{
            Context = 'competitive-peripheral'
            Label = 'Competitive peripheral precision'
            Model = 'Predator Cestus 535'
            Quote = '“move first, stay sharp, and finish clean.”'
            Explanation = 'Compresses tracking, response, and control into a short, action-led competitive promise.'
            Url = 'https://www.acer.com/us-en/predator/accessories/gaming-mice/predator-cestus-535'
        }
    )

    Assert-Check ($writingSectionMatch.Value -match 'aria-labelledby="writing-proof-title"' -and $writingHtml.Contains('<h3 id="writing-proof-title">One Predator voice, adapted to four buyer contexts.</h3>')) 'Selected Writing Voice has the approved accessible heading' 'Selected Writing Voice heading or accessible label is missing or altered'
    Assert-Check ($writingCards.Count -eq 6) 'Selected Writing Voice contains exactly six examples' 'Selected Writing Voice must contain exactly six examples'
    Assert-Check ($writingHtml -notmatch '(?i)<(?:picture|video|iframe|embed|object)\b' -and [regex]::Matches($writingHtml, '<img\b').Count -eq 3) 'Selected Writing Voice contains exactly three page captures and no embedded media' 'Selected Writing Voice page-capture or media boundary is incorrect'
    Assert-Check ($writingHtml -notmatch 'monitors/x35' -and $writingHtml.Contains('aria-labelledby="display-writing-title"')) 'Display-writing group replaces the unavailable Predator X35 source' 'Display-writing grouping is missing or the obsolete link remains'
    Assert-Check ($writingHtml -notmatch 'class="[^"]*case-number[^"]*"') 'Selected Writing Voice remains unnumbered' 'Selected Writing Voice uses numbered-case styling'
    Assert-Check ($html -notmatch '(?is)<nav\b.*?href="#writing-proof".*?</nav>') 'Selected Writing Voice remains outside navigation' 'Selected Writing Voice has been added to navigation'
    Assert-Check ($writingHtml.Contains($writingScopeSentence)) 'Selected Writing Voice preserves the exact shared authorship boundary' 'Selected Writing Voice shared authorship boundary is missing or altered'

    $previousWritingIndex = -1
    foreach ($fixture in $writingFixtures) {
        $fixtureClass = if ($fixture.Context.StartsWith('display-')) { 'display-writing-card' } else { 'writing-proof-card' }
        $headingTag = if ($fixture.Context.StartsWith('display-')) { 'h5' } else { 'h4' }
        $contextOpen = "<article class=`"$fixtureClass`" data-writing-context=`"$($fixture.Context)`">"
        $modelIndex = $writingHtml.IndexOf("<$headingTag>$($fixture.Model)</$headingTag>", [System.StringComparison]::Ordinal)
        $approvedQuote = "<blockquote cite=`"$($fixture.Url)`">$($fixture.Quote)</blockquote>"
        $approvedAnchorStart = "<a class=`"text-link`" href=`"$($fixture.Url)`" target=`"_blank`" rel=`"noopener noreferrer`">"
        $fixtureComplete = $writingHtml.Contains($contextOpen) -and
            $writingHtml.Contains("<p class=`"writing-proof-label`">$($fixture.Label)</p>") -and
            $writingHtml.Contains("<$headingTag>$($fixture.Model)</$headingTag>") -and
            $writingHtml.Contains($approvedQuote) -and
            $writingHtml.Contains("<p>$($fixture.Explanation)</p>") -and
            $writingHtml.Contains($approvedAnchorStart)
        Assert-Check $fixtureComplete "Selected writing example is exact: $($fixture.Model)" "Selected writing example is missing or altered: $($fixture.Model)"
        Assert-Check ($modelIndex -gt $previousWritingIndex) "Selected writing order is correct through $($fixture.Model)" "Selected writing examples are out of approved order at $($fixture.Model)"
        $previousWritingIndex = $modelIndex
    }

    $writingQuotes = [regex]::Matches($writingHtml, '<blockquote\b[^>]*>.*?</blockquote>', 'IgnoreCase,Singleline')
    $writingLinks = [regex]::Matches($writingHtml, '<a\b[^>]*class="[^"]*text-link[^"]*"[^>]*>', 'IgnoreCase')
    Assert-Check ($writingQuotes.Count -eq 6 -and $writingLinks.Count -eq 6) 'Selected Writing Voice uses one quote and one source link per example' 'Selected Writing Voice quote or source-link count is incorrect'
    Assert-Check (@($writingLinks | Where-Object { $_.Value -notmatch 'target="_blank"' -or $_.Value -notmatch 'rel="noopener noreferrer"' }).Count -eq 0) 'All selected-writing source links use safe external-link attributes' 'A selected-writing source link is missing target or noopener noreferrer'

    $writingForbiddenPattern = '(?i)\b(?:complete|entire)\s+page\s+(?:authorship|ownership)\b|\bpartner[- ]language\s+authorship\b|\bsole\s+(?:author|owner|ownership)\b|\b(?:owned|created)\s+(?:the\s+)?(?:product summary|final visual design|page production)\b|\b(?:pre[- ]AI|before AI|AI[- ]written)\b|\b(?:award-winning|resulted in|drove|increased)\b'
    Assert-Check ($writingHtml -notmatch $writingForbiddenPattern) 'Selected Writing Voice avoids unsupported ownership, outcome, award, and AI claims' 'Selected Writing Voice contains an unsupported ownership, outcome, award, or AI claim'

    $writingSectionIndex = $html.IndexOf('id="writing-proof"', [System.StringComparison]::Ordinal)
    $architectureIndex = $html.IndexOf('<section class="portfolio-architecture"', [System.StringComparison]::Ordinal)
    $displayIndex = $html.IndexOf('id="display-proof"', [System.StringComparison]::Ordinal)
    $hubIndex = $html.IndexOf('id="technology-hub"', [System.StringComparison]::Ordinal)
    Assert-Check ($hubIndex -ge 0 -and $writingSectionIndex -gt $hubIndex -and $displayIndex -gt $writingSectionIndex) 'Selected Writing Voice follows the Technology Hub and precedes Display Messaging Proof' 'Selected Writing Voice placement is incorrect'

    $writingCssTarget = '.writing-proof .text-link{display:inline-block;padding:.55rem 0}'
    Assert-Check ($styles.Contains($writingCssTarget)) 'Selected-writing links enforce 44px targets' 'Selected-writing link target sizing is missing or altered'

    $writingLedgerPresent = $ledger.Contains('Official pages verify the published wording and product context only; authorship is user-attested.') -and
        $ledger.Contains('Do not transfer the 2026 display-launch contribution boundary to the historical display-writing group.') -and
        $ledger.Contains('Metadata, structured data, navigation, downloadable portfolio PDF, and résumé remain unchanged.')
    Assert-Check $writingLedgerPresent 'Decision ledger preserves selected-writing evidence and artifact boundaries' 'Decision ledger is missing selected-writing evidence or artifact boundaries'
}

$displayCards = [regex]::Matches($html, '<article\b[^>]*class="[^"]*display-proof-card[^"]*"[^>]*>', 'IgnoreCase')
Assert-Check ($displayCards.Count -le 2) 'Display proof uses no more than two products' 'Display proof contains more than two product cards'
$displaySectionMatch = [regex]::Match($html, '(?s)<section\b[^>]*id="display-proof"[^>]*>.*?</section>', 'IgnoreCase')
$displayBreadthSentence = "These two 2026 launches are selected recent proof from broader assigned Predator and Acer Nitro gaming-display work across much of Clark’s Acer tenure."
$displayContrastSentence = 'Predator XB273K 3D prioritizes immersive depth and 4K detail. Predator X34 F1 prioritizes competition-grade speed while preserving ultrawide QD-OLED image quality.'
$displayIntroExact = "<p class=`"display-proof-intro`">$displayBreadthSentence $displayContrastSentence</p>"
Assert-Check ($displaySectionMatch.Success -and $displaySectionMatch.Value.Contains($displayIntroExact)) 'Display proof introduces the exact approved breadth and product contrast' 'Display proof breadth sentence or existing product contrast is missing, altered, or reordered'
$displayBreadthForbiddenPattern = '(?is)\b(?:all|every|entire)\b.{0,35}\b(?:gaming[- ]?)?(?:monitor|display)\s+portfolio\b|\b\d+\+?\s+(?:gaming[- ]?)?(?:monitors?|displays?)\b|\b(?:Predator X35|Predator Z57)\b|\b(?:older|historical|earlier)\b.{0,120}\b(?:product summar(?:y|ies)|page structure|image approval|final visual design|production)\b'
Assert-Check ($displaySectionMatch.Success -and $displaySectionMatch.Value -notmatch $displayBreadthForbiddenPattern) 'Public display proof avoids total-portfolio, count, historical-product, and transferred-scope claims' 'Public display proof contains an unaudited total/count, historical product, or transferred recent-launch scope'
$displayBreadthLedgerPresent = $ledger.Contains('broad assigned Predator and Acer Nitro gaming-monitor coverage over roughly a decade/much of his Acer tenure') -and
    $ledger.Contains('Predator X35 was removed after its official page became unavailable.') -and
    $ledger.Contains('Predator X34 OLED, Predator Z57 MiniLED, and Predator X39 OLED appear only as historical display-writing proof')
Assert-Check $displayBreadthLedgerPresent 'Decision ledger preserves the display-breadth and historical-evidence boundary' 'Decision ledger is missing the approved display-breadth or historical-product boundary'

if ($PublicationReady) {
    $displaySectionPresent = $displaySectionMatch.Success
    Assert-Check $displaySectionPresent 'Publication gate: verified display proof is a complete section' 'Publication gate: verified display proof section is missing'
    Assert-Check ($displayCards.Count -eq 2) 'Publication gate: display proof contains exactly two verified products' 'Publication gate: display proof must contain exactly two product cards'
    Assert-Check ($displayCards.Count -eq 2 -and @($displayCards | Where-Object { $_.Value -match 'data-display-verified="true"' }).Count -eq 2) 'Publication gate: both display products are marked verified' 'Publication gate: every display product must be marked verified'

    if ($displaySectionPresent) {
        $displayModuleHtml = $displaySectionMatch.Value
        $scopeSentence = "Across both assigned launches, Clark owned global English product-page writing and KSP/message hierarchy; handled claims, disclaimers, and specification validation; defined page structure and overall layout direction; and co-owned image approval. Product Marketing owned the product summaries, and a designer completed the final visual design and page implementation."
        $xbUrl = 'https://www.acer.com/us-en/predator/monitors/xb3-3d'
        $x34Url = 'https://www.acer.com/us-en/predator/monitors/x34-qd-oled'
        $announcementUrl = 'https://news.acer.com/acers-new-predator-and-nitro-monitors-bring-gaming-experiences-to-life'
        $immersiveCard = [regex]::Match($displayModuleHtml, '(?s)<article class="display-proof-card" data-display-verified="true" data-display-priority="immersive">.*?</article>', 'IgnoreCase')
        $competitiveCard = [regex]::Match($displayModuleHtml, '(?s)<article class="display-proof-card" data-display-verified="true" data-display-priority="competitive">.*?</article>', 'IgnoreCase')

        Assert-Check ($displaySectionMatch.Value -match 'aria-labelledby="display-proof-title"' -and $displayModuleHtml.Contains('<h3 id="display-proof-title">Two displays. Two buyer priorities.</h3>')) 'Publication gate: display proof heading and accessible label are complete' 'Publication gate: display proof heading or accessible label is missing'
        Assert-Check ($displayModuleHtml.Contains('Display messaging proof · Announced May 29, 2026')) 'Publication gate: display announcement date is explicit' 'Publication gate: exact display announcement date is missing'
        Assert-Check ($immersiveCard.Success -and $competitiveCard.Success) 'Publication gate: immersive and competitive priorities are each represented once' 'Publication gate: exact immersive and competitive card priorities are required'
        Assert-Check ($immersiveCard.Value.Contains('<h4>Predator XB273K 3D</h4>') -and $competitiveCard.Value.Contains('<h4>Predator X34 F1</h4>')) 'Publication gate: exact canonical display names are present' 'Publication gate: exact canonical display names are missing or mapped to the wrong priority'
        Assert-Check ($immersiveCard.Value.Contains('src="assets/predator-xb273k-3d.jpg"') -and $competitiveCard.Value.Contains('src="assets/predator-x34-f1.jpg"')) 'Publication gate: exact approved display image sources are used' 'Publication gate: approved display image sources are missing or mapped to the wrong product'

        $displayImages = [regex]::Matches($displayModuleHtml, '<img\b[^>]*>', 'IgnoreCase')
        $validDisplayImages = @($displayImages | Where-Object {
            $_.Value -match '\bsrc="[^"]+"' -and
            $_.Value -match '\balt="[^"]+"' -and
            $_.Value -match '\bwidth="\d+"' -and
            $_.Value -match '\bheight="\d+"' -and
            $_.Value -match '\bloading="lazy"'
        })
        Assert-Check ($displayImages.Count -eq 2 -and $validDisplayImages.Count -eq 2) 'Publication gate: both display products have complete lazy-loaded evidence images' 'Publication gate: display proof must contain exactly two images with source, alt text, dimensions, and lazy loading'
        Assert-Check ($displayModuleHtml.Contains("href=`"$xbUrl`"") -and $displayModuleHtml.Contains("href=`"$x34Url`"") -and ([regex]::Matches($displayModuleHtml, '(?i)family page').Count -eq 2)) 'Publication gate: both official family-page links are exact and clearly labeled' 'Publication gate: exact official family-page links or labels are missing'
        Assert-Check ($displayModuleHtml.Contains("href=`"$announcementUrl`"")) 'Publication gate: official display announcement link is exact' 'Publication gate: official display announcement link is missing'
        Assert-Check ($displayModuleHtml.Contains($scopeSentence)) 'Publication gate: exact shared display scope is present' 'Publication gate: exact shared display scope sentence is missing or altered'

        $placeholderPattern = '(?i)\b(?:tbd|placeholder|coming soon|to be confirmed|pending confirmation|model name)\b'
        $unsupportedDisplayOwnershipPattern = '(?is)Clark.{0,120}\b(?:owned|created|led|completed|executed|produced)\b.{0,80}\b(?:product summar(?:y|ies)|reviewer guide|photograph(?:y|ic)?|final visual design|page (?:production|implementation))\b|\bsole (?:visual|image) approval\b'
        Assert-Check ($displayModuleHtml -notmatch $placeholderPattern) 'Publication gate: display proof contains no placeholder or speculative text' 'Publication gate: display proof contains placeholder or speculative text'
        Assert-Check ($displayModuleHtml -notmatch $unsupportedDisplayOwnershipPattern) 'Publication gate: display proof contains no unsupported ownership phrase' 'Publication gate: display proof contains unsupported photography, design, production, summary, guide, or sole-approval ownership'
    }

    Assert-Check ($html -notmatch [regex]::Escape('Global English copymaster plus review and approval of global product-page visual content where supported.')) 'Publication gate: obsolete generic display boundary is absent' 'Publication gate: obsolete generic display boundary remains'
}

$architectureRows = @(
    @{ Label = 'Predator Helios'; Model = 'Predator Helios 18 AI' },
    @{ Label = 'Predator Triton'; Model = 'Predator Triton 14 AI' },
    @{ Label = 'Neo variants (Predator Helios Neo / Predator Triton Neo)'; Model = 'Assigned Predator Helios Neo / Predator Triton Neo launches' },
    @{ Label = 'Predator Orion'; Model = 'Predator Orion X' },
    @{ Label = 'Acer Nitro'; Model = 'Acer Nitro 17' },
    @{ Label = 'Acer Nitro V'; Model = 'Acer Nitro V 15' }
)
foreach ($row in $architectureRows) {
    $rowPresent = $html.Contains($row.Label) -and $html.Contains($row.Model)
    Assert-Check $rowPresent "Architecture row exists: $($row.Label) / $($row.Model)" "Architecture row is missing: $($row.Label) / $($row.Model)"
}

$orionAudience = 'Desktop messaging shaped around performance, chassis, cooling, and upgrade story'
$orionContribution = "Clark wrote the global English product-page copy and messaging/KSP hierarchy; defined the page structure, content hierarchy, and overall layout direction; and presented Predator Orion X during the 2023 next@acer Global Press Conference. Specialist teams handled final visual production and page implementation."
$orionAnnouncement = 'https://news.acer.com/acer-unleashes-the-predator-orion-x-desktop-and-curved-monitors-for-gaming-enthusiasts'
$orionSourcePresent = $html.Contains("href=`"$orionAnnouncement`"")
$orionAwardInventoryAbsent = -not $html.Contains('Predator Orion X award context:') -and
    -not $html.Contains('href="https://www.acer.com/gb-en/awards/2024"') -and
    -not $html.Contains('href="https://www.taiwanexcellence.org/en/award/product/1130588"')
Assert-Check ($html.Contains($orionAudience)) 'Predator Orion family and audience wording is preserved' 'Predator Orion family or audience wording is missing or altered'
Assert-Check ($html.Contains($orionContribution)) 'Predator Orion X contribution and specialist-production boundary are exact' 'Predator Orion X contribution or specialist-production boundary is missing or altered'
Assert-Check $orionSourcePresent 'Predator Orion X uses the approved official announcement' 'The required Predator Orion X official announcement is missing or altered'
Assert-Check $orionAwardInventoryAbsent 'Representative coverage omits the isolated Predator Orion X product-award inventory' 'Representative coverage contains the removed Predator Orion X product-award note or sources'
Assert-Check ($html.Contains('<strong>Gaming desktops</strong><span>Predator Orion X; Predator Orion 7000; Acer Nitro 70</span>')) 'Gaming-desktop coverage uses the exact three representative products' 'Gaming-desktop coverage is missing or differs from the approved three-product list'
$desktopSearchGuardPattern = '(?is)(?:Predator Orion 7000|Acer Nitro 70).{0,100}\b(?:flagship|gold standard|most flagship|identical platform)\b|\b(?:flagship|gold standard|most flagship|identical platform)\b.{0,100}(?:Predator Orion 7000|Acer Nitro 70)|Clark.{0,100}\b(?:sole\s+(?:SEO|GEO)|cod(?:e|ed|ing)|CMS|schema|rankings?|traffic|conversions?)\b|Clark.{0,100}\b(?:owned|led)\b.{0,60}\b(?:Predator Orion 7000|Acer Nitro 70)\b.{0,60}\b(?:page|launch)\b'
Assert-Check ($html -notmatch $desktopSearchGuardPattern) 'Desktop coverage and Hub search proof avoid unsupported status, technical ownership, and outcomes' 'Desktop coverage or Hub search proof contains an unsupported status, technical-ownership, page/launch-ownership, or outcome claim'
$desktopEvidenceBoundaryPresent = $ledger.Contains('Clark attests to substantial writing for Predator Orion 7000 and distinct messaging for Acer Nitro 70.') -and
    $ledger.Contains('Predator CycloneX 360 is not Acer Nitro CycloneX 360') -and
    $ledger.Contains('validate the separate names and current positioning only, not Clark''s authorship, page ownership, or launch ownership.')
Assert-Check $desktopEvidenceBoundaryPresent 'Decision ledger preserves desktop authorship and technology-name boundaries' 'Decision ledger is missing the approved Predator Orion 7000, Acer Nitro 70, or CycloneX evidence boundary'
$orionUnsupportedPattern = '(?is)Clark.{0,100}\b(?:designed|created)\b.{0,60}\b(?:Predator Orion X|industrial design)\b|Clark.{0,100}\b(?:owned|led)\b.{0,60}\b(?:event|keynote|page implementation|visual production)\b'
Assert-Check ($html -notmatch $orionUnsupportedPattern) 'Predator Orion X avoids unsupported design, event, keynote, and implementation ownership' 'Predator Orion X contains an unsupported design, event, keynote, or implementation claim'

Assert-Check ($html -notmatch '(?i)performed well') 'No unsupported “performed well” claim exists' 'Found prohibited “performed well” outcome claim'
$neoSafetyText = $html.Replace('no single standalone Neo tier is asserted', '')
$unqualifiedNeoPattern = '(?i)\bNeo\s+(?:(?:is|as)\s+(?:an?\s+)?)?(?:standalone|entry|value|mainstream|mid|premium|upper|performance)?\s*tier\b'
Assert-Check ($neoSafetyText -notmatch $unqualifiedNeoPattern) 'No unqualified Neo tier is asserted' 'Found prohibited unqualified Neo tier language'
$orionLadderPattern = '(?is)\bOrion\b.{0,100}\b(?:Neo|X|3000|5000|7000)\b.{0,80}\b(?:tier|ladder)\b|\b(?:Neo|X|3000|5000|7000)\b.{0,80}\bOrion\b.{0,80}\b(?:tier|ladder)\b'
Assert-Check ($html -notmatch $orionLadderPattern) 'No inferred Orion ladder is published' 'Found prohibited inferred Orion ladder language'

Assert-Check ($html -notmatch '(?i)reviewer guides') 'Reviewer guide remains singular' 'Found prohibited plural “reviewer guides”'
Assert-Check ($html -match 'Reviewer guide: Predator Atlas 8 only') 'Atlas-only reviewer-guide scope is explicit' 'Atlas-only reviewer-guide scope is missing'

$resumePath = Join-Path $ProjectRoot 'downloads\Clark_Gurden_Resume_2026.pdf'
if (Test-Path -LiteralPath $resumePath) {
    $resumePython = (Get-Command $PythonExecutable -ErrorAction Stop).Source
    $resumeReadCode = 'from pypdf import PdfReader; import sys; print(" ".join(" ".join(p.extract_text().split()) for p in PdfReader(sys.argv[1]).pages))'
    $resumeText = (& $resumePython -c $resumeReadCode $resumePath) -join ' '
    if ($LASTEXITCODE -ne 0) { throw 'Public resume PDF text extraction failed' }
    # October 19 user-supplied replacement, approved for publication. This file
    # supplies current content fixtures without changing website scope boundaries.
    $approvedResumeHash = 'C6AF5D64126D1E1F79859E57F4595BD8B36BA9BA44707DE67525CB9B810EDD44'
    # A binary rebuild can change this hash without changing approved text.
    # Keep this diagnostic advisory; the content assertions below are blocking.
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $resumePath).Hash -ne $approvedResumeHash) {
        Write-Warning 'Resume binary differs from the October 19 reference. Inspect the rendered PDF; content validation continues.'
    }
    else {
        Write-Host 'INFO  Resume matches the October 19 reference binary'
    }
    Assert-Check ($resumeText.Contains('Senior Technology Copywriter | Product Messaging, Positioning and Launches')) 'Resume has the approved positioning header' 'Resume positioning header is missing or stale'
    Assert-Check ($resumeText.Contains('Greater Lansing, Michigan | U.S. Remote | Authorized to work in the U.S.') -and $resumeText.Contains('(517) 643-4602')) 'Resume has the approved location, authorization, and contact details' 'Resume location, authorization, or contact details differ from the approved file'
    Assert-Check ($resumeText.Contains('Global Headquarters, Taipei, Taiwan | April 2016 to July 2026') -and $resumeText.Contains('Marketing Supervisor, Head Gaming Copywriter | June 2021 to July 2026')) 'Resume retains historical Acer location, tenure, and verified role title' 'Resume historical Acer identity or dates are missing or altered'
    Assert-Check ($resumeText.Contains('20 to 30 Predator and Nitro launches annually')) 'Resume retains the approved annual launch scale' 'Resume annual launch scale is missing or altered'
    Assert-Check ($resumeText -notmatch '80\+' -and $html -notmatch '80\+') 'No disputed product-sheet volume is published' 'Disputed product-sheet volume remains public'
    Assert-Check ($resumeText -notmatch 'owning global positioning and go-to-market') 'Resume avoids overly broad sole-ownership language' 'Resume contains overly broad positioning/GTM ownership language'
    Assert-Check ($resumeText -notmatch '(?i)performed well') 'Resume contains no unsupported “performed well” claim' 'Resume contains prohibited “performed well” outcome language'
    $resumeNeoSafetyText = $resumeText.Replace('no standalone Neo tier', '')
    Assert-Check ($resumeNeoSafetyText -notmatch $unqualifiedNeoPattern) 'Resume asserts no unqualified Neo tier' 'Resume contains prohibited unqualified Neo tier language'
    Assert-Check ($resumeText -notmatch $orionLadderPattern) 'Resume publishes no inferred Orion ladder' 'Resume contains prohibited inferred Orion ladder language'
}
else {
    Assert-Check $false '' 'Downloadable resume is missing'
}

$thronosLinks = [regex]::Matches($html, 'href="([^"]*thronos[^"]*)"', 'IgnoreCase') |
    ForEach-Object { $_.Groups[1].Value }
$invalidThronosLinks = @($thronosLinks | Where-Object { $_ -notmatch 'thronos-air' })
Assert-Check ($invalidThronosLinks.Count -eq 0) 'No original-Thronos live-page link exists' 'An original-Thronos link may point to a dead page'

$requiredAnchors = @('top', 'work', 'systems', 'about', 'main')
foreach ($anchor in $requiredAnchors) {
    $anchorPattern = 'id="{0}"' -f [regex]::Escape($anchor)
    Assert-Check ($html -match $anchorPattern) "Internal anchor exists: #$anchor" "Missing internal anchor: #$anchor"
}

if ($failures.Count -gt 0) {
    Write-Host "`nValidation failed with $($failures.Count) issue(s)." -ForegroundColor Red
    exit 1
}

Write-Host "`nAll portfolio checks passed." -ForegroundColor Green
