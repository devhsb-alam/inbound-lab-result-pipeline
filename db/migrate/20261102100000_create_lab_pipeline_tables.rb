class CreateLabPipelineTables < ActiveRecord::Migration[7.1]
  def change
    create_table :tenants do |t|
      t.string :name, null: false
      t.timestamps
    end

    create_table :patients do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :external_id
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.date :date_of_birth, null: false
      t.timestamps
    end
    add_index :patients, [:tenant_id, :external_id], unique: true

    create_table :providers do |t|
      t.references :tenant, null: false, foreign_key: true
      t.string :npi
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.timestamps
    end
    add_index :providers, [:tenant_id, :npi], unique: true

    create_table :lab_orders do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :patient, null: false, foreign_key: true
      t.references :provider, null: false, foreign_key: true
      t.string :test_number, null: false
      t.integer :status, null: false, default: 0
      t.timestamps
    end
    add_index :lab_orders, [:tenant_id, :test_number], unique: true

    create_table :lab_results do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :patient, null: false, foreign_key: true
      t.references :provider, null: false, foreign_key: true
      t.references :lab_order, foreign_key: true
      t.string :correlation_id, null: false
      t.datetime :resulted_at, null: false
      t.timestamps
    end
    add_index :lab_results, [:tenant_id, :correlation_id], unique: true

    create_table :observation_values do |t|
      t.references :lab_result, null: false, foreign_key: true
      t.string :test_name, null: false
      t.string :loinc_code
      t.string :value, null: false
      t.string :unit
      t.string :reference_range
      t.string :abnormal_flag, null: false
      t.timestamps
    end

    create_table :provider_review_tasks do |t|
      t.references :tenant, null: false, foreign_key: true
      t.references :provider, null: false, foreign_key: true
      t.references :lab_result, null: false, foreign_key: true
      t.string :task_type, null: false
      t.string :title, null: false
      t.integer :priority, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.timestamps
    end
    add_index :provider_review_tasks, [:lab_result_id, :status], unique: true,
      where: "status = 0", name: "index_open_review_tasks_on_result"
  end
end
