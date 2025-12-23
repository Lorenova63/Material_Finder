# NVL_Material_Finder

# Copyright NVL & AI

require "sketchup.rb"
require "extensions.rb"

module MaterialUsageInspector

  AUTHOR      = "NVL & AI"
  CONTACT     = "#{AUTHOR} at"
  COPYRIGHT   = "#{AUTHOR} #{Time.now.year}"
  DESCRIPTION =
    "List all components that uses a specific material. "\
    "Useful to determine if a material can be safely deleted."
  ID          =  File.basename __FILE__, ".rb"
  NAME        = "NVL_Material_Finder"
  VERSION     = "1.0.0"

  PLUGIN_ROOT = File.expand_path(File.dirname(__FILE__))

  PLUGIN_DIR = File.join(PLUGIN_ROOT, ID)

  ex = SketchupExtension.new(NAME, File.join(PLUGIN_DIR, "core"))
  ex.description = DESCRIPTION
  ex.version     = VERSION
  ex.copyright   = COPYRIGHT
  ex.creator     = AUTHOR
  Sketchup.register_extension(ex, true)

end
