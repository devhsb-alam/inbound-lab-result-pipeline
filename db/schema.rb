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

ActiveRecord::Schema[7.2].define(version: 2026_11_02_100000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "lab_orders", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "patient_id", null: false
    t.bigint "provider_id", null: false
    t.string "test_number", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["patient_id"], name: "index_lab_orders_on_patient_id"
    t.index ["provider_id"], name: "index_lab_orders_on_provider_id"
    t.index ["tenant_id", "test_number"], name: "index_lab_orders_on_tenant_id_and_test_number", unique: true
    t.index ["tenant_id"], name: "index_lab_orders_on_tenant_id"
  end

  create_table "lab_results", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "patient_id", null: false
    t.bigint "provider_id", null: false
    t.bigint "lab_order_id"
    t.string "correlation_id", null: false
    t.datetime "resulted_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lab_order_id"], name: "index_lab_results_on_lab_order_id"
    t.index ["patient_id"], name: "index_lab_results_on_patient_id"
    t.index ["provider_id"], name: "index_lab_results_on_provider_id"
    t.index ["tenant_id", "correlation_id"], name: "index_lab_results_on_tenant_id_and_correlation_id", unique: true
    t.index ["tenant_id"], name: "index_lab_results_on_tenant_id"
  end

  create_table "observation_values", force: :cascade do |t|
    t.bigint "lab_result_id", null: false
    t.string "test_name", null: false
    t.string "loinc_code"
    t.string "value", null: false
    t.string "unit"
    t.string "reference_range"
    t.string "abnormal_flag", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lab_result_id"], name: "index_observation_values_on_lab_result_id"
  end

  create_table "patients", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "external_id"
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.date "date_of_birth", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "external_id"], name: "index_patients_on_tenant_id_and_external_id", unique: true
    t.index ["tenant_id"], name: "index_patients_on_tenant_id"
  end

  create_table "provider_review_tasks", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.bigint "provider_id", null: false
    t.bigint "lab_result_id", null: false
    t.string "task_type", null: false
    t.string "title", null: false
    t.integer "priority", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lab_result_id", "status"], name: "index_open_review_tasks_on_result", unique: true, where: "(status = 0)"
    t.index ["lab_result_id"], name: "index_provider_review_tasks_on_lab_result_id"
    t.index ["provider_id"], name: "index_provider_review_tasks_on_provider_id"
    t.index ["tenant_id"], name: "index_provider_review_tasks_on_tenant_id"
  end

  create_table "providers", force: :cascade do |t|
    t.bigint "tenant_id", null: false
    t.string "npi"
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id", "npi"], name: "index_providers_on_tenant_id_and_npi", unique: true
    t.index ["tenant_id"], name: "index_providers_on_tenant_id"
  end

  create_table "tenants", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "lab_orders", "patients"
  add_foreign_key "lab_orders", "providers"
  add_foreign_key "lab_orders", "tenants"
  add_foreign_key "lab_results", "lab_orders"
  add_foreign_key "lab_results", "patients"
  add_foreign_key "lab_results", "providers"
  add_foreign_key "lab_results", "tenants"
  add_foreign_key "observation_values", "lab_results"
  add_foreign_key "patients", "tenants"
  add_foreign_key "provider_review_tasks", "lab_results"
  add_foreign_key "provider_review_tasks", "providers"
  add_foreign_key "provider_review_tasks", "tenants"
  add_foreign_key "providers", "tenants"
end
