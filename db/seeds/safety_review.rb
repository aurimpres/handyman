# frozen_string_literal: true
# Safety audit remediation (idempotent). Loaded by db/seeds.rb and by the
# `guides:safety_review` rake task. See docs/audit-complet-cumdreg-v3.md.

# Work too dangerous or legally restricted for a DIY step-by-step session —
# kept readable but flagged informational (no interactive repair session).
safety_informational_slugs = %w[
  verificare-si-strangere-borne-in-tabloul-electric
  montare-apometru-suplimentar-bransament
]

# Guides mis-rated as too easy for the real risk involved.
safety_difficulty_overrides = {
  "inlocuire-siguranta-fuzibila-la-tablou"          => :avansat,
  "inlocuire-robinet-de-siguranta-boiler"           => :avansat,
  "montare-vas-de-expansiune"                       => :avansat,
  "montare-priza-exterior-rezistenta-la-umiditate"  => :intermediar,
  "inlocuire-priza-electrica-de-pardoseala"         => :intermediar
}

safety_informational_slugs.each do |slug|
  Guide.where(slug: slug).update_all(informational: true)
end

safety_difficulty_overrides.each do |slug, difficulty|
  Guide.where(slug: slug).update_all(difficulty: Guide.difficulties.fetch(difficulty.to_s))
end
