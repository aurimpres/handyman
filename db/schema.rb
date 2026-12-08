# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_08_000007) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "affiliate_conversions", force: :cascade do |t|
    t.string "network", default: "profitshare", null: false
    t.string "external_id", null: false
    t.string "order_id"
    t.decimal "commission_amount", precision: 10, scale: 2
    t.string "currency", default: "RON"
    t.string "status"
    t.string "advertiser"
    t.datetime "converted_at"
    t.jsonb "raw", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["network", "external_id"], name: "index_affiliate_conversions_on_network_and_external_id", unique: true
  end

  create_table "ai_calls", force: :cascade do |t|
    t.bigint "repair_session_id"
    t.string "model", null: false
    t.integer "input_tokens"
    t.integer "output_tokens"
    t.integer "duration_ms"
    t.integer "estimated_cost_cents", default: 0
    t.string "call_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "response"
    t.text "prompt"
    t.index ["call_type"], name: "index_ai_calls_on_call_type"
    t.index ["created_at"], name: "index_ai_calls_on_created_at"
    t.index ["repair_session_id"], name: "index_ai_calls_on_repair_session_id"
  end

  create_table "ai_interactions", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "matched_guide_id"
    t.string "kind", default: "text", null: false
    t.text "query_text"
    t.text "answer_text"
    t.string "status"
    t.boolean "shared", default: false, null: false
    t.datetime "shared_at"
    t.integer "likes_count", default: 0, null: false
    t.integer "dislikes_count", default: 0, null: false
    t.boolean "hidden", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["matched_guide_id"], name: "index_ai_interactions_on_matched_guide_id"
    t.index ["shared", "hidden"], name: "index_ai_interactions_on_shared_and_hidden"
    t.index ["user_id", "created_at"], name: "index_ai_interactions_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_ai_interactions_on_user_id"
  end

  create_table "auth_sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "user_agent"
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_auth_sessions_on_user_id"
  end

  create_table "checkouts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "stripe_session_id", null: false
    t.integer "credits", null: false
    t.boolean "fulfilled", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["stripe_session_id"], name: "index_checkouts_on_stripe_session_id", unique: true
    t.index ["user_id"], name: "index_checkouts_on_user_id"
  end

  create_table "favorites", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "guide_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guide_id"], name: "index_favorites_on_guide_id"
    t.index ["user_id", "guide_id"], name: "index_favorites_on_user_id_and_guide_id", unique: true
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "guide_approvals", force: :cascade do |t|
    t.bigint "guide_id", null: false
    t.bigint "specialist_profile_id", null: false
    t.boolean "confirmed_by_admin", default: false, null: false
    t.bigint "confirmed_by_id"
    t.datetime "confirmed_at"
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["confirmed_by_admin"], name: "index_guide_approvals_on_confirmed_by_admin"
    t.index ["guide_id", "specialist_profile_id"], name: "index_guide_approvals_on_guide_id_and_specialist_profile_id", unique: true
    t.index ["guide_id"], name: "index_guide_approvals_on_guide_id"
    t.index ["specialist_profile_id"], name: "index_guide_approvals_on_specialist_profile_id"
  end

  create_table "guide_requests", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "query_text", null: false
    t.string "status", default: "pending", null: false
    t.bigint "guide_id"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guide_id"], name: "index_guide_requests_on_guide_id"
    t.index ["status", "created_at"], name: "index_guide_requests_on_status_and_created_at"
    t.index ["user_id"], name: "index_guide_requests_on_user_id"
  end

  create_table "guide_tools", force: :cascade do |t|
    t.bigint "guide_id", null: false
    t.bigint "tool_id", null: false
    t.integer "quantity", default: 1
    t.boolean "required", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guide_id", "tool_id"], name: "index_guide_tools_on_guide_id_and_tool_id", unique: true
    t.index ["guide_id"], name: "index_guide_tools_on_guide_id"
    t.index ["tool_id"], name: "index_guide_tools_on_tool_id"
  end

  create_table "guides", force: :cascade do |t|
    t.string "title", null: false
    t.string "slug", null: false
    t.string "category", null: false
    t.integer "difficulty", default: 0, null: false
    t.integer "estimated_time", null: false, comment: "minutes"
    t.boolean "requires_power_off", default: false, null: false
    t.vector "embedding", limit: 768
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.integer "reviews_count", default: 0, null: false
    t.integer "helpful_count", default: 0, null: false
    t.boolean "informational", default: false, null: false
    t.string "recommended_product"
    t.string "recommended_product_url"
    t.datetime "announced_at"
    t.index ["category"], name: "index_guides_on_category"
    t.index ["slug"], name: "index_guides_on_slug", unique: true
  end

  create_table "home_items", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.string "category", default: "altele", null: false
    t.string "brand"
    t.string "model"
    t.text "notes"
    t.date "installed_on"
    t.date "last_maintenance_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "created_at"], name: "index_home_items_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_home_items_on_user_id"
  end

  create_table "job_requests", force: :cascade do |t|
    t.bigint "specialist_profile_id", null: false
    t.bigint "user_id", null: false
    t.bigint "ai_interaction_id"
    t.text "problem_text", null: false
    t.string "category"
    t.string "contact_name"
    t.string "contact_phone", null: false
    t.string "contact_email"
    t.jsonb "fisa", default: {}, null: false
    t.string "status", default: "sent", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "status_updated_at"
    t.index ["ai_interaction_id"], name: "index_job_requests_on_ai_interaction_id"
    t.index ["specialist_profile_id"], name: "index_job_requests_on_specialist_profile_id"
    t.index ["user_id"], name: "index_job_requests_on_user_id"
  end

  create_table "maintenance_reminders", force: :cascade do |t|
    t.bigint "home_item_id", null: false
    t.bigint "user_id", null: false
    t.string "task", null: false
    t.integer "interval_months", default: 12, null: false
    t.date "next_due_on", null: false
    t.bigint "guide_id"
    t.date "last_notified_on"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "next_due_on"], name: "index_maintenance_reminders_on_active_and_next_due_on"
    t.index ["guide_id"], name: "index_maintenance_reminders_on_guide_id"
    t.index ["home_item_id"], name: "index_maintenance_reminders_on_home_item_id"
    t.index ["user_id"], name: "index_maintenance_reminders_on_user_id"
  end

  create_table "recovery_codes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "code_digest", null: false
    t.datetime "consumed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_recovery_codes_on_user_id"
  end

  create_table "repair_sessions", force: :cascade do |t|
    t.bigint "guide_id", null: false
    t.integer "current_step_position", default: 1, null: false
    t.string "status", default: "active", null: false
    t.string "session_token", null: false
    t.string "confirmed_gates", default: [], array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "saved_at"
    t.index ["guide_id"], name: "index_repair_sessions_on_guide_id"
    t.index ["session_token"], name: "index_repair_sessions_on_session_token", unique: true
    t.index ["status"], name: "index_repair_sessions_on_status"
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "guide_id", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "helpful", default: true, null: false
    t.index ["guide_id"], name: "index_reviews_on_guide_id"
    t.index ["user_id", "guide_id"], name: "index_reviews_on_user_id_and_guide_id", unique: true
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "session_photos", force: :cascade do |t|
    t.bigint "repair_session_id", null: false
    t.bigint "step_id"
    t.datetime "purge_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["purge_at"], name: "index_session_photos_on_purge_at"
    t.index ["repair_session_id"], name: "index_session_photos_on_repair_session_id"
    t.index ["step_id"], name: "index_session_photos_on_step_id"
  end

  create_table "settings", force: :cascade do |t|
    t.string "key", null: false
    t.string "value"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_settings_on_key", unique: true
  end

  create_table "solid_cache_entries", force: :cascade do |t|
    t.binary "key", null: false
    t.binary "value", null: false
    t.datetime "created_at", null: false
    t.bigint "key_hash", null: false
    t.integer "byte_size", null: false
    t.index ["byte_size"], name: "index_solid_cache_entries_on_byte_size"
    t.index ["key_hash", "byte_size"], name: "index_solid_cache_entries_on_key_hash_and_byte_size"
    t.index ["key_hash"], name: "index_solid_cache_entries_on_key_hash", unique: true
  end

  create_table "solid_queue_batch_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "batch_id", null: false
    t.datetime "created_at", null: false
    t.index ["batch_id"], name: "index_solid_queue_batch_executions_on_batch_id"
    t.index ["job_id"], name: "index_solid_queue_batch_executions_on_job_id", unique: true
  end

  create_table "solid_queue_batches", force: :cascade do |t|
    t.string "active_job_batch_id"
    t.string "description"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_failure"
    t.text "metadata"
    t.integer "total_jobs", default: 0, null: false
    t.integer "completed_jobs", default: 0, null: false
    t.integer "failed_jobs", default: 0, null: false
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_batch_id"], name: "index_solid_queue_batches_on_active_job_batch_id", unique: true
    t.index ["finished_at"], name: "index_solid_queue_batches_on_finished_at"
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.string "concurrency_key", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
    t.string "queue_name", null: false
    t.string "class_name", null: false
    t.text "arguments"
    t.integer "priority", default: 0, null: false
    t.string "active_job_id"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "batch_id"
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["batch_id"], name: "index_solid_queue_jobs_on_batch_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.bigint "supervisor_id"
    t.integer "pid", null: false
    t.string "hostname"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
    t.string "key", null: false
    t.string "schedule", null: false
    t.string "command", limit: 2048
    t.string "class_name"
    t.text "arguments"
    t.string "queue_name"
    t.integer "priority", default: 0
    t.boolean "static", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "specialist_profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "status", default: 0, null: false
    t.string "display_name", null: false
    t.string "slug", null: false
    t.string "category"
    t.string "phone"
    t.boolean "phone_public", default: true, null: false
    t.string "website"
    t.string "address"
    t.text "description"
    t.boolean "featured", default: false, null: false
    t.integer "call_clicks_count", default: 0, null: false
    t.datetime "approved_at"
    t.bigint "approved_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "credential_type"
    t.boolean "accepts_leads", default: true, null: false
    t.string "county"
    t.index ["featured"], name: "index_specialist_profiles_on_featured"
    t.index ["slug"], name: "index_specialist_profiles_on_slug", unique: true
    t.index ["status"], name: "index_specialist_profiles_on_status"
    t.index ["user_id"], name: "index_specialist_profiles_on_user_id", unique: true
  end

  create_table "steps", force: :cascade do |t|
    t.bigint "guide_id", null: false
    t.integer "position", null: false
    t.string "title", null: false
    t.text "instruction", null: false
    t.boolean "safety_gate", default: false, null: false
    t.text "gate_question"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guide_id", "position"], name: "index_steps_on_guide_id_and_position", unique: true
    t.index ["guide_id"], name: "index_steps_on_guide_id"
  end

  create_table "stop_conditions", force: :cascade do |t|
    t.bigint "guide_id", null: false
    t.string "description", null: false
    t.text "user_message", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guide_id"], name: "index_stop_conditions_on_guide_id"
  end

  create_table "tools", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.string "category", default: "generale", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "affiliate_url"
    t.index ["category"], name: "index_tools_on_category"
    t.index ["name"], name: "index_tools_on_name", unique: true
  end

  create_table "trusted_devices", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "token_digest", null: false
    t.datetime "expires_at", null: false
    t.string "user_agent"
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_trusted_devices_on_token_digest", unique: true
    t.index ["user_id"], name: "index_trusted_devices_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.integer "credits", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "email_verified_at"
    t.string "email_verification_code"
    t.string "email_verification_token"
    t.string "password_reset_code"
    t.string "password_reset_token"
    t.datetime "password_reset_expires_at"
    t.datetime "ai_consent_at"
    t.boolean "admin", default: false, null: false
    t.boolean "notify_maintenance", default: true, null: false
    t.boolean "notify_guide_requests", default: true, null: false
    t.boolean "notify_specialist", default: true, null: false
    t.boolean "notify_admin", default: true, null: false
    t.boolean "notify_updates", default: true, null: false
    t.string "otp_secret"
    t.datetime "totp_confirmed_at"
    t.boolean "email_otp_enabled", default: false, null: false
    t.string "login_otp_digest"
    t.datetime "login_otp_sent_at"
    t.bigint "last_totp_at"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["email_verification_token"], name: "index_users_on_email_verification_token", unique: true
    t.index ["password_reset_token"], name: "index_users_on_password_reset_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "ai_calls", "repair_sessions"
  add_foreign_key "ai_interactions", "guides", column: "matched_guide_id"
  add_foreign_key "ai_interactions", "users"
  add_foreign_key "auth_sessions", "users"
  add_foreign_key "checkouts", "users"
  add_foreign_key "favorites", "guides"
  add_foreign_key "favorites", "users"
  add_foreign_key "guide_approvals", "guides"
  add_foreign_key "guide_approvals", "specialist_profiles"
  add_foreign_key "guide_requests", "guides"
  add_foreign_key "guide_requests", "users"
  add_foreign_key "guide_tools", "guides"
  add_foreign_key "guide_tools", "tools"
  add_foreign_key "home_items", "users"
  add_foreign_key "job_requests", "ai_interactions"
  add_foreign_key "job_requests", "specialist_profiles"
  add_foreign_key "job_requests", "users"
  add_foreign_key "maintenance_reminders", "guides"
  add_foreign_key "maintenance_reminders", "home_items"
  add_foreign_key "maintenance_reminders", "users"
  add_foreign_key "recovery_codes", "users"
  add_foreign_key "repair_sessions", "guides"
  add_foreign_key "reviews", "guides"
  add_foreign_key "reviews", "users"
  add_foreign_key "session_photos", "repair_sessions"
  add_foreign_key "session_photos", "steps"
  add_foreign_key "solid_queue_batch_executions", "solid_queue_batches", column: "batch_id", on_delete: :cascade
  add_foreign_key "solid_queue_batch_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "specialist_profiles", "users"
  add_foreign_key "steps", "guides"
  add_foreign_key "stop_conditions", "guides"
  add_foreign_key "trusted_devices", "users"
end
