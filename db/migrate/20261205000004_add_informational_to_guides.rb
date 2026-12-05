class AddInformationalToGuides < ActiveRecord::Migration[8.1]
  def change
    # Informational guides describe a job that is too dangerous or legally
    # restricted for a DIY step-by-step session (e.g. work upstream of the main
    # breaker, or on a sealed utility connection). They stay readable but cannot
    # be started as an interactive repair session.
    add_column :guides, :informational, :boolean, default: false, null: false
  end
end
