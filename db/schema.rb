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

ActiveRecord::Schema[7.1].define(version: 2026_06_22_114124) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "content_items", force: :cascade do |t|
    t.string "source", null: false
    t.string "external_id", null: false
    t.string "content_type", null: false
    t.string "title", null: false
    t.jsonb "metadata", default: {}
    t.integer "tier", null: false
    t.datetime "fetched_at"
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_type", "tier", "expires_at"], name: "index_content_items_on_content_type_and_tier_and_expires_at"
    t.index ["source", "external_id"], name: "index_content_items_on_source_and_external_id", unique: true
  end

  create_table "content_types", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "genres", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "source"
    t.string "external_id"
    t.integer "priority"
  end

  create_table "notification_settings", force: :cascade do |t|
    t.bigint "user_preferences_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "frequency"
    t.boolean "enabled"
    t.index ["user_preferences_id"], name: "index_notification_settings_on_user_preferences_id"
  end

  create_table "user_preferences", force: :cascade do |t|
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_user_preferences_on_user_id"
  end

  create_table "user_preferences_content_types", force: :cascade do |t|
    t.bigint "user_preference_id"
    t.bigint "content_type_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_type_id"], name: "index_user_preferences_content_types_on_content_type_id"
    t.index ["user_preference_id"], name: "index_user_preferences_content_types_on_user_preference_id"
  end

  create_table "user_preferences_genres", force: :cascade do |t|
    t.bigint "user_preference_id"
    t.bigint "genre_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["genre_id"], name: "index_user_preferences_genres_on_genre_id"
    t.index ["user_preference_id"], name: "index_user_preferences_genres_on_user_preference_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "telegram_id"
    t.index ["telegram_id"], name: "index_users_on_telegram_id", unique: true
  end

end
