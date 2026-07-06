#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Converts db/schema.rb into a DBML file (schema.dbml) for dbdiagram.io.
# Usage: ruby bin/schema_to_dbml.rb [path/to/schema.rb] [output.dbml]

# TODO: review

require "set"
require "json"

SCHEMA_PATH = ARGV[0] || File.join(__dir__, "..", "db", "schema.rb")
OUT_PATH    = ARGV[1] || File.join(__dir__, "..", "schema.dbml")

TYPE_MAP = {
  string: "varchar", text: "text", integer: "int", bigint: "bigint",
  boolean: "boolean", datetime: "timestamp", date: "date", float: "float",
  decimal: "decimal", jsonb: "jsonb", json: "json", binary: "binary"
}.freeze

Column = Struct.new(:name, :type, :options)
Table  = Struct.new(:name, :columns, :indexes, :options)

class ColumnRecorder
  def initialize(table)
    @table = table
  end

  def method_missing(type, name, **options)
    @table.columns << Column.new(name.to_s, type, options)
  end

  def respond_to_missing?(*) = true

  def index(columns, **options)
    @table.indexes << { columns: Array(columns).map(&:to_s), options: options }
  end

  def timestamps(**options)
    @table.columns << Column.new("created_at", :datetime, options.merge(null: false))
    @table.columns << Column.new("updated_at", :datetime, options.merge(null: false))
  end
end

class SchemaRecorder
  attr_reader :tables

  def initialize
    @tables = []
  end

  def create_table(name, **options)
    table = Table.new(name.to_s, [], [], options)
    @tables << table
    yield ColumnRecorder.new(table) if block_given?
  end

  def method_missing(*) = nil
  def respond_to_missing?(*) = true
end

module ActiveRecord
  class Schema
    def self.[](_version) = self

    def self.define(*, &block)
      recorder = SchemaRecorder.new
      recorder.instance_eval(&block)
      recorder
    end
  end
end

recorder = eval(File.read(SCHEMA_PATH), binding, SCHEMA_PATH) # rubocop:disable Security/Eval
table_names = recorder.tables.map(&:name).to_set

def guess_ref_table(base, table_names)
  return base if table_names.include?(base)

  plural = base.end_with?("y") ? "#{base[0..-2]}ies" : "#{base}s"
  return plural if table_names.include?(plural)

  nil
end

lines = []
refs  = []

recorder.tables.each do |table|
  lines << "Table #{table.name} {"

  unless table.options[:id] == false
    lines << "  id bigint [pk, increment]"
  end

  table.columns.each do |col|
    dbml_type = TYPE_MAP.fetch(col.type, col.type.to_s)
    attrs = []
    attrs << "not null" if col.options[:null] == false
    if col.options.key?(:default) && !col.options[:default].nil?
      default = col.options[:default]
      literal = %i[jsonb json].include?(col.type) ? "`'#{default.to_json}'`" : default.inspect
      attrs << "default: #{literal}"
    end
    suffix = attrs.empty? ? "" : " [#{attrs.join(', ')}]"
    lines << "  #{col.name} #{dbml_type}#{suffix}"

    next unless col.name.end_with?("_id")

    base = col.name.delete_suffix("_id")
    ref_table = guess_ref_table(base, table_names)
    refs << "Ref: #{table.name}.#{col.name} > #{ref_table}.id" if ref_table
  end

  unless table.indexes.empty?
    lines << ""
    lines << "  Indexes {"
    table.indexes.each do |idx|
      cols = idx[:columns].length == 1 ? idx[:columns].first : "(#{idx[:columns].join(', ')})"
      attrs = []
      attrs << "unique" if idx[:options][:unique]
      attrs << "name: #{idx[:options][:name].inspect}" if idx[:options][:name]
      lines << "    #{cols}#{attrs.empty? ? '' : " [#{attrs.join(', ')}]"}"
    end
    lines << "  }"
  end

  lines << "}"
  lines << ""
end

lines.concat(refs)

File.write(OUT_PATH, lines.join("\n") + "\n")
puts "Wrote #{OUT_PATH} (#{recorder.tables.size} tables, #{refs.size} inferred refs)"
