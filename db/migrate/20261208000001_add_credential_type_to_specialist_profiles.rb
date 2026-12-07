class AddCredentialTypeToSpecialistProfiles < ActiveRecord::Migration[8.1]
  def change
    # Declared authorization type (PFA / SRL / ANRE / ISCIR / Altele) — a trust
    # signal shown on the public profile once approved.
    add_column :specialist_profiles, :credential_type, :string
  end
end
