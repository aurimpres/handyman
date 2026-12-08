class AddLeadFieldsToSpecialistProfiles < ActiveRecord::Migration[8.1]
  def change
    # accepts_leads = the "disponibil" flag (receives job requests by email).
    # county = coarse location ("zona ta") for the directory filter.
    add_column :specialist_profiles, :accepts_leads, :boolean, default: true, null: false
    add_column :specialist_profiles, :county, :string
  end
end
