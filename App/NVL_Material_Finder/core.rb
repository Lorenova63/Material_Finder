# NVL_Material_Finder

# Copyright NVL (https://lorenovax@gmail.com)
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.

require 'erb'
require 'json'
require_relative 'Settings'

module NVL_Material_Finder
  NAME = "Material Finder"
  @@export_dir = nil
  @@last_material = nil

  def self.uses_material?(entity, material)
    (entity.respond_to?(:material) && entity.material == material) || (entity.respond_to?(:back_material) && entity.back_material == material)
  end

  def self.entities_use_material?(entities, material)
    entities.any? do |e|
      uses_material?(e, material) ||
      if e.is_a?(Sketchup::ComponentInstance)
        entities_use_material?(e.definition.entities, material)
      elsif e.is_a?(Sketchup::Group)
        entities_use_material?(e.entities, material)
      else
        false
      end
    end
  end

  def self.inspect_material_usage

    model = Sketchup.active_model
    definitions = model.definitions.to_a
    
    @@export_dir ||= Settings.get('export_dir', (model.path ? File.dirname(model.path) : Dir.pwd))
    # @@export_dir ||= (model.path ? File.dirname(model.path) : Dir.pwd)
    @@last_material = nil

    # Adjust the dialog size and position here
    width = Settings.get('width', 400)
    height = Settings.get('height', 800)
    left = Settings.get('left', 10)
    top = Settings.get('top', 150)

    material = model.materials.current
    unless material
      UI.messagebox("No current material. Select a material in the material browser and try again.")
      UI.show_inspector("Materials")
      return
    end

    used_by = definitions.to_a.select { |d| entities_use_material?(d.entities, material) }.map(&:name).sort
    used_by.unshift("<<MODEL ROOT>>") if entities_use_material?(model.entities, material)
    @@last_material = material.display_name
    if used_by.empty?
      msg = "Current material (#{material.display_name}) isn't used in model."
      UI.messagebox(msg)
      return
    end

    # Create HTML dialog
    dialog = UI::WebDialog.new({
      :dialog_title => NAME,
      :scrollable => true,
      :resizable => true,
      :width => width,
      :height => height,
      :left => left,
      :top => top
    })  

    template_path = File.join(__dir__, 'ui', 'template.html')
    html = ERB.new(File.read(template_path)).result(binding)

    dialog.set_html(html)

    dialog.add_action_callback("export") do |dialog, params|
      
      timestamp = Time.now.strftime('%Y%m%d%_H%M')
      
      file_name = "#{material.display_name}_#{timestamp}.txt"
      file_path = File.join(@@export_dir, file_name)
      begin
        File.open(file_path, "w") do |f|
          f.puts material.display_name
          used_by.each { |name| f.puts name }
        end
        UI.messagebox("Exported to #{file_path}")
      rescue => e
        UI.messagebox("Error exporting file: #{e.message}")
      end
    end

    dialog.add_action_callback("select_dir") do |dialog, params|
      dir = UI.select_directory
      if dir
        @@export_dir = dir
        Settings.set('export_dir', dir)
        dialog.execute_script("document.getElementById('exportDir').value = #{dir.to_json};")
        dialog.bring_to_front
      end
    end


    # dialog.add_action_callback("select_dir") do |dialog, params|
    #   dir = UI.select_directory
    #   if dir
    #     @@export_dir = dir
    #     dialog.execute_script("document.getElementById('exportDir').value = #{dir.to_json};")
    #     dialog.bring_to_front
    #   end
    # end


    dialog.add_action_callback("refresh") do |dialog, params|
      material = model.materials.current
      if material
        used_by = definitions.select { |d| entities_use_material?(d.entities, material) }.map(&:name).sort
        used_by.unshift("<<MODEL ROOT>>") if entities_use_material?(model.entities, material)
        html_list = used_by.map { |s| "<li>#{s}</li>" }.join
        dialog.execute_script("document.getElementById('usageList').innerHTML = #{html_list.to_json};")
        dialog.execute_script("document.getElementById('materialName').value = #{material.display_name.to_json};")
        dialog.bring_to_front
      else
        UI.messagebox("No current material.")
      end
    end

    dialog.add_action_callback("check_material") do |dialog, params|
      current = model.materials.current
      if current && current.display_name != @@last_material
        @@last_material = current.display_name
        dialog.execute_script("document.getElementById('materialName').value = #{current.display_name.to_json};")
        used_by = definitions.select { |d| entities_use_material?(d.entities, current) }.map(&:name).sort
        used_by.unshift("<<MODEL ROOT>>") if entities_use_material?(model.entities, current)
        html_list = used_by.map { |s| "<li>#{s}</li>" }.join
        dialog.execute_script("document.getElementById('usageList').innerHTML = #{html_list.to_json};")
        dialog.bring_to_front
      end
    end

    dialog.show

    nil

  end

  menu = UI.menu("Plugins")
  menu.add_item(NAME) { inspect_material_usage }

end