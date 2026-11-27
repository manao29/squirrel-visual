#!/usr/bin/env ruby
# encoding: utf-8

require 'yaml'
require 'json'
require 'fileutils'
require 'time'

cmd = ARGV[0]
rime_dir = ARGV[1] || File.expand_path('~/Library/Rime')

def load_yaml_safe(path)
  return {} unless File.exist?(path)
  data = YAML.load_file(path)
  data.is_a?(Hash) ? data : {}
rescue => e
  STDERR.puts "WARN: failed to parse #{path}: #{e.message}"
  {}
end

def hex_str(val)
  return nil if val.nil?
  if val.is_a?(Integer)
    if val > 0xFFFFFF
      format('0x%08X', val)
    else
      format('0x%06X', val)
    end
  else
    val.to_s
  end
end

def to_int_or_nil(val)
  return nil if val.nil?
  Integer(val.to_s)
rescue
  nil
end

def to_bool_or_nil(val)
  return nil if val.nil?
  return val if val == true || val == false
  s = val.to_s.downcase
  return true if s == 'true'
  return false if s == 'false'
  nil
end

def read_state(rime_dir)
  sq_custom = load_yaml_safe(File.join(rime_dir, 'squirrel.custom.yaml'))
  sq_patch = sq_custom['patch'].is_a?(Hash) ? sq_custom['patch'] : {}
  sq_build = load_yaml_safe(File.join(rime_dir, 'build', 'squirrel.yaml'))
  sq_build_style = sq_build['style'].is_a?(Hash) ? sq_build['style'] : {}

  # Style getter: prefer squirrel.custom.yaml patch, fallback to build/squirrel.yaml
  get_style = lambda do |key, default|
    nested = sq_patch['style'].is_a?(Hash) ? sq_patch['style'][key] : nil
    v = sq_patch.key?("style/#{key}") ? sq_patch["style/#{key}"] : nested
    v = sq_build_style[key] if v.nil?
    v.nil? ? default : v
  end

  # Collect themes from build/squirrel.yaml and squirrel.custom.yaml
  themes_map = {}
  if sq_build['preset_color_schemes'].is_a?(Hash)
    sq_build['preset_color_schemes'].each do |id, h|
      next unless h.is_a?(Hash)
      themes_map[id.to_s] = h.dup
    end
  end

  custom_theme_ids = {}
  sq_patch.each do |k, v|
    if k.to_s.start_with?('preset_color_schemes/') && v.is_a?(Hash)
      id = k.to_s.sub('preset_color_schemes/', '')
      themes_map[id] = (themes_map[id] || {}).merge(v)
      custom_theme_ids[id] = true
    end
  end
  if sq_patch['preset_color_schemes'].is_a?(Hash)
    sq_patch['preset_color_schemes'].each do |id, v|
      next unless v.is_a?(Hash)
      themes_map[id.to_s] = (themes_map[id.to_s] || {}).merge(v)
      custom_theme_ids[id.to_s] = true
    end
  end

  featured_order = %w[snippy_royal copper_dune clear_stream harbor_frost celadon_breeze peach_haze camellia_glow ginkgo_dawn sprout_milk apricot_letter lilac_mist quiet_harbor]
  themes = themes_map.map do |id, h|
    {
      id: id,
      name: (h['name'] || id).to_s,
      author: (h['author'] || '').to_s,
      backColor: hex_str(h['back_color']) || '0xFFFFFF',
      borderColor: hex_str(h['border_color']),
      candidateTextColor: hex_str(h['candidate_text_color']) || hex_str(h['text_color']) || '0x222222',
      labelColor: hex_str(h['label_color']) || hex_str(h['comment_text_color']) || '0x888888',
      commentTextColor: hex_str(h['comment_text_color']) || '0x888888',
      textColor: hex_str(h['text_color']) || '0x444444',
      hilitedTextColor: hex_str(h['hilited_text_color']) || hex_str(h['text_color']) || '0x111111',
      hilitedBackColor: hex_str(h['hilited_back_color']),
      hilitedCandidateBackColor: hex_str(h['hilited_candidate_back_color']) || '0xCE7539',
      hilitedCandidateTextColor: hex_str(h['hilited_candidate_text_color']) || '0xFFFFFF',
      hilitedCandidateLabelColor: hex_str(h['hilited_candidate_label_color']) || hex_str(h['hilited_candidate_text_color']) || '0xFFFFFF',
      hilitedCommentTextColor: hex_str(h['hilited_comment_text_color']) || '0xEEEEEE',
      cornerRadius: to_int_or_nil(h['corner_radius']),
      hilitedCornerRadius: to_int_or_nil(h['hilited_corner_radius']),
      shadowSize: to_int_or_nil(h['shadow_size']),
      borderHeight: to_int_or_nil(h['border_height']),
      borderWidth: to_int_or_nil(h['border_width']),
      layout: h['candidate_list_layout']&.to_s,
      inlinePreedit: to_bool_or_nil(h['inline_preedit']),
      fontFace: h['font_face']&.to_s,
      fontPoint: to_int_or_nil(h['font_point']),
      labelFontPoint: to_int_or_nil(h['label_font_point']),
      candidateFormat: h['candidate_format']&.to_s,
      translucency: to_bool_or_nil(h['translucency']),
      showPaging: to_bool_or_nil(h['show_paging']),
      isCustom: !!custom_theme_ids[id]
    }
  end.sort_by do |t|
    idx = featured_order.index(t[:id])
    [idx ? 0 : 1, idx || 999, t[:name].downcase]
  end

  # Liur schema + custom
  liur_schema = load_yaml_safe(File.join(rime_dir, 'liur.schema.yaml'))
  liur_custom = load_yaml_safe(File.join(rime_dir, 'liur.custom.yaml'))
  liur_patch = liur_custom['patch'].is_a?(Hash) ? liur_custom['patch'] : {}
  liur_switches = liur_schema['switches'].is_a?(Array) ? liur_schema['switches'] : []

  switch_val = lambda do |idx, fallback|
    key = "switches/@#{idx}/reset"
    if liur_patch.key?(key)
      to_int_or_nil(liur_patch[key]) == 1
    elsif liur_switches[idx].is_a?(Hash) && !liur_switches[idx]['reset'].nil?
      to_int_or_nil(liur_switches[idx]['reset']) == 1
    else
      fallback
    end
  end

  simplifier_tips = liur_patch['simplifier/tips'] ||
                    (liur_patch['simplifier'].is_a?(Hash) ? liur_patch['simplifier']['tips'] : nil) ||
                    (liur_schema['simplifier'].is_a?(Hash) ? liur_schema['simplifier']['tips'] : nil) ||
                    'all'

  enable_completion = if liur_patch.key?('translator/enable_completion')
                        !!liur_patch['translator/enable_completion']
                      elsif liur_schema['translator'].is_a?(Hash) && !liur_schema['translator']['enable_completion'].nil?
                        !!liur_schema['translator']['enable_completion']
                      else
                        true
                      end

  # Default custom + default
  def_yaml = load_yaml_safe(File.join(rime_dir, 'default.yaml'))
  def_custom = load_yaml_safe(File.join(rime_dir, 'default.custom.yaml'))
  def_patch = def_custom['patch'].is_a?(Hash) ? def_custom['patch'] : {}

  menu_patch = def_patch['menu'].is_a?(Hash) ? def_patch['menu'] : {}
  menu_base = def_yaml['menu'].is_a?(Hash) ? def_yaml['menu'] : {}
  page_size = to_int_or_nil(def_patch['menu/page_size'] || menu_patch['page_size'] || menu_base['page_size']) || 5
  alt_select_keys = (def_patch['menu/alternative_select_keys'] || menu_patch['alternative_select_keys'] || '0123456789').to_s

  enabled_schemas = []
  raw_list = def_patch['schema_list'] || def_yaml['schema_list'] || []
  if raw_list.is_a?(Array)
    raw_list.each do |item|
      enabled_schemas << item['schema'].to_s if item.is_a?(Hash) && item['schema']
    end
  end

  available_schemas = Dir.glob(File.join(rime_dir, '*.schema.yaml')).sort.map do |path|
    sc = load_yaml_safe(path)
    meta = sc['schema'].is_a?(Hash) ? sc['schema'] : {}
    sid = (meta['schema_id'] || File.basename(path, '.schema.yaml')).to_s
    sname = (meta['name'] || sid).to_s
    { id: sid, name: sname }
  end

  ascii_patch = def_patch['ascii_composer'].is_a?(Hash) ? def_patch['ascii_composer'] : {}
  switch_key = ascii_patch['switch_key'].is_a?(Hash) ? ascii_patch['switch_key'] : {}
  ascii_base = def_yaml['ascii_composer'].is_a?(Hash) ? def_yaml['ascii_composer'] : {}
  switch_key_base = ascii_base['switch_key'].is_a?(Hash) ? ascii_base['switch_key'] : {}

  get_sk = lambda { |k, d| (switch_key[k] || switch_key_base[k] || d).to_s }

  user_yaml = load_yaml_safe(File.join(rime_dir, 'user.yaml'))
  active_schema = (user_yaml.dig('var', 'previously_selected_schema') || enabled_schemas.first || 'liur').to_s

  backups_dir = File.join(rime_dir, 'tools', 'RimeControl', 'backups')
  backups = if Dir.exist?(backups_dir)
              Dir.children(backups_dir)
                 .select { |d| File.directory?(File.join(backups_dir, d)) }
                 .sort.reverse.first(15)
            else
              []
            end

  show_notif = sq_patch['show_notifications_when'] || sq_build['show_notifications_when'] || 'appropriate'

  {
    rimeDir: rime_dir,
    activeSchema: active_schema,
    style: {
      lightScheme: get_style.call('color_scheme', 'copper_dune').to_s,
      darkScheme: get_style.call('color_scheme_dark', 'clear_stream').to_s,
      candidateListLayout: get_style.call('candidate_list_layout', 'linear').to_s,
      candidateFormat: get_style.call('candidate_format', '%c %@').to_s,
      inlinePreedit: !!get_style.call('inline_preedit', true),
      fontFace: get_style.call('font_face', 'PingFangSC-Regular').to_s,
      fontPoint: to_int_or_nil(get_style.call('font_point', 17)) || 17,
      labelFontPoint: to_int_or_nil(get_style.call('label_font_point', 12)) || 12,
      cornerRadius: to_int_or_nil(get_style.call('corner_radius', 9)) || 9,
      hilitedCornerRadius: to_int_or_nil(get_style.call('hilited_corner_radius', 9)) || 9,
      borderHeight: to_int_or_nil(get_style.call('border_height', -2)) || -2,
      borderWidth: to_int_or_nil(get_style.call('border_width', 0)) || 0,
      shadowSize: to_int_or_nil(get_style.call('shadow_size', 0)) || 0,
      translucency: !!get_style.call('translucency', false),
      showPaging: !!get_style.call('show_paging', false),
      showNotificationsWhen: show_notif.to_s
    },
    themes: themes,
    liur: {
      enableCompletion: enable_completion,
      simplifierTips: simplifier_tips.to_s,
      liuW2cDefault: switch_val.call(2, false),
      extendedCharsetDefault: switch_val.call(3, false),
      simplificationDefault: switch_val.call(4, true),
      zhTwDefault: switch_val.call(5, false)
    },
    defaults: {
      pageSize: page_size,
      alternativeSelectKeys: alt_select_keys,
      enabledSchemas: enabled_schemas,
      availableSchemas: available_schemas,
      shiftLBehavior: get_sk.call('Shift_L', 'clear'),
      shiftRBehavior: get_sk.call('Shift_R', 'clear'),
      capsLockBehavior: get_sk.call('Caps_Lock', 'noop')
    },
    backups: backups
  }
end

def yaml_scalar(val)
  case val
  when TrueClass then 'true'
  when FalseClass then 'false'
  when Integer, Float then val.to_s
  else
    s = val.to_s
    if s.match?(/\A[A-Za-z0-9_.\-]+\z/) && !%w[true false null yes no on off].include?(s.downcase)
      s
    else
      '"' + s.gsub('\\', '\\\\').gsub('"', '\\"') + '"'
    end
  end
end

# Patch top-level keys under `patch:` (2-space indented) while preserving comments and blocks.
def upsert_patch_keys(content, kv_map)
  lines = content.lines
  unless lines.any? { |l| l.match?(/\Apatch:\s*(#.*)?\z/) }
    lines = ["patch:\n"] + lines
  end

  patch_idx = lines.index { |l| l.match?(/\Apatch:\s*(#.*)?\z/) }
  # Insert anchor: right after last consecutive 2-space scalar line near top of patch (before preset_color_schemes)
  first_scheme_idx = lines.index { |l| l.match?(/\A  preset_color_schemes\//) } || lines.length

  kv_map.each do |raw_key, val|
    formatted_val = yaml_scalar(val)
    # Match either unquoted key or double-quoted key at 2-space indent
    key_patterns = [
      /\A  #{Regexp.escape(raw_key)}:\s*.*$/,
      /\A  "#{Regexp.escape(raw_key)}":\s*.*$/
    ]
    found_idx = lines.index { |l| key_patterns.any? { |re| l.match?(re) } }
    key_out = raw_key.include?('@') ? "\"#{raw_key}\"" : raw_key
    new_line = "  #{key_out}: #{formatted_val}\n"

    if found_idx
      lines[found_idx] = new_line
    else
      insert_at = [patch_idx + 1, first_scheme_idx].min
      # Advance past initial comment lines immediately under patch:
      while insert_at < first_scheme_idx && lines[insert_at].match?(/\A\s*(#.*)?\z/)
        insert_at += 1
      end
      lines.insert(insert_at, new_line)
      first_scheme_idx += 1
    end
  end
  lines.join
end

# Patch keys inside a specific `  preset_color_schemes/<id>:` block in squirrel.custom.yaml
def upsert_scheme_keys(content, scheme_id, kv_map)
  lines = content.lines
  header_re = /\A  preset_color_schemes\/#{Regexp.escape(scheme_id)}:\s*(#.*)?\z/
  start_idx = lines.index { |l| l.match?(header_re) }
  return content unless start_idx

  end_idx = start_idx + 1
  while end_idx < lines.length
    line = lines[end_idx]
    break if line.match?(/\A  \S/) || line.match?(/\A\S/)
    end_idx += 1
  end

  kv_map.each do |k, val|
    formatted_val = yaml_scalar(val)
    re = /\A    #{Regexp.escape(k)}:\s*.*$/
    rel_idx = (start_idx + 1...end_idx).find { |i| lines[i].match?(re) }
    new_line = "    #{k}: #{formatted_val}\n"
    if rel_idx
      lines[rel_idx] = new_line
    else
      # Insert before trailing blank lines of the block
      ins = end_idx
      ins -= 1 while ins > start_idx + 1 && lines[ins - 1].strip.empty?
      lines.insert(ins, new_line)
      end_idx += 1
    end
  end
  lines.join
end

def patch_default_custom(content, defaults)
  lines = content.lines

  # Update page_size (under menu: at 4-space indent)
  if defaults['pageSize']
    ps = defaults['pageSize'].to_i
    idx = lines.index { |l| l.match?(/\A    page_size:\s*/) }
    if idx
      lines[idx] = "    page_size: #{ps}\n"
    end
  end

  # Update alternative_select_keys
  if defaults['alternativeSelectKeys']
    ask = yaml_scalar(defaults['alternativeSelectKeys'].to_s)
    idx = lines.index { |l| l.match?(/\A    alternative_select_keys:\s*/) }
    if idx
      lines[idx] = "    alternative_select_keys: #{ask}\n"
    end
  end

  # Update switch_key line under ascii_composer
  if defaults['shiftLBehavior'] && defaults['shiftRBehavior'] && defaults['capsLockBehavior']
    idx = lines.index { |l| l.match?(/\A    switch_key:\s*/) }
    if idx
      sk = "{Caps_Lock: #{defaults['capsLockBehavior']}, Control_L: noop, Control_R: noop, Eisu_toggle: clear, Shift_L: #{defaults['shiftLBehavior']}, Shift_R: #{defaults['shiftRBehavior']}}"
      lines[idx] = "    switch_key: #{sk}\n"
    end
  end

  # Update schema_list block
  if defaults['enabledSchemas'].is_a?(Array) && !defaults['enabledSchemas'].empty?
    s_idx = lines.index { |l| l.match?(/\A  schema_list:\s*(#.*)?\z/) }
    if s_idx
      e_idx = s_idx + 1
      while e_idx < lines.length
        l = lines[e_idx]
        break if l.match?(/\A  \S/) || l.match?(/\A\S/)
        e_idx += 1
      end
      new_block = defaults['enabledSchemas'].map { |s| "    - schema: #{s}\n" }
      lines[s_idx + 1...e_idx] = new_block
    end
  end

  lines.join
end

def atomic_write_yaml(path, new_content)
  # Validate YAML syntax before writing
  parsed = YAML.safe_load(new_content, aliases: true)
  raise "Invalid YAML structure in #{File.basename(path)}" unless parsed.is_a?(Hash)
  tmp = "#{path}.rimecontrol.tmp"
  File.write(tmp, new_content, mode: 'w', encoding: 'UTF-8')
  FileUtils.mv(tmp, path)
end

def backup_configs(rime_dir)
  ts = Time.now.strftime('%Y%m%d-%H%M%S')
  bdir = File.join(rime_dir, 'tools', 'RimeControl', 'backups', ts)
  FileUtils.mkdir_p(bdir)
  %w[squirrel.custom.yaml default.custom.yaml liur.custom.yaml].each do |fname|
    src = File.join(rime_dir, fname)
    FileUtils.cp(src, File.join(bdir, fname)) if File.exist?(src)
  end
  ts
end

def write_state(rime_dir, payload)
  backup_id = backup_configs(rime_dir)

  # 1. squirrel.custom.yaml
  if payload['style'].is_a?(Hash)
    st = payload['style']
    sq_path = File.join(rime_dir, 'squirrel.custom.yaml')
    sq_content = File.exist?(sq_path) ? File.read(sq_path, encoding: 'UTF-8') : "patch:\n"

    style_updates = {
      'style/color_scheme' => st['lightScheme'],
      'style/color_scheme_dark' => st['darkScheme'],
      'style/candidate_list_layout' => st['candidateListLayout'],
      'style/candidate_format' => st['candidateFormat'],
      'style/inline_preedit' => !!st['inlinePreedit'],
      'style/font_face' => st['fontFace'],
      'style/font_point' => st['fontPoint'].to_i,
      'style/label_font_point' => st['labelFontPoint'].to_i,
      'style/corner_radius' => st['cornerRadius'].to_i,
      'style/hilited_corner_radius' => st['hilitedCornerRadius'].to_i,
      'style/border_height' => st['borderHeight'].to_i,
      'style/border_width' => st['borderWidth'].to_i,
      'style/shadow_size' => st['shadowSize'].to_i,
      'style/translucency' => !!st['translucency'],
      'style/show_paging' => !!st['showPaging'],
      'show_notifications_when' => st['showNotificationsWhen']
    }.reject { |_, v| v.nil? }

    sq_content = upsert_patch_keys(sq_content, style_updates)

    if payload['applyStyleToActiveTheme'] && st['lightScheme']
      scheme_updates = {
        'candidate_list_layout' => st['candidateListLayout'],
        'candidate_format' => st['candidateFormat'],
        'inline_preedit' => !!st['inlinePreedit'],
        'font_face' => st['fontFace'],
        'font_point' => st['fontPoint'].to_i,
        'label_font_point' => st['labelFontPoint'].to_i,
        'corner_radius' => st['cornerRadius'].to_i,
        'hilited_corner_radius' => st['hilitedCornerRadius'].to_i,
        'border_height' => st['borderHeight'].to_i,
        'border_width' => st['borderWidth'].to_i,
        'shadow_size' => st['shadowSize'].to_i,
        'translucency' => !!st['translucency'],
        'show_paging' => !!st['showPaging']
      }
      sq_content = upsert_scheme_keys(sq_content, st['lightScheme'].to_s, scheme_updates)
    end

    atomic_write_yaml(sq_path, sq_content)
  end

  # 2. liur.custom.yaml
  if payload['liur'].is_a?(Hash)
    lr = payload['liur']
    lr_path = File.join(rime_dir, 'liur.custom.yaml')
    lr_content = File.exist?(lr_path) ? File.read(lr_path, encoding: 'UTF-8') : "patch:\n"

    lr_updates = {
      'translator/enable_completion' => !!lr['enableCompletion'],
      'simplifier/tips' => lr['simplifierTips'].to_s,
      'switches/@2/reset' => lr['liuW2cDefault'] ? 1 : 0,
      'switches/@3/reset' => lr['extendedCharsetDefault'] ? 1 : 0,
      'switches/@4/reset' => lr['simplificationDefault'] ? 1 : 0,
      'switches/@5/reset' => lr['zhTwDefault'] ? 1 : 0
    }
    lr_content = upsert_patch_keys(lr_content, lr_updates)
    atomic_write_yaml(lr_path, lr_content)
  end

  # 3. default.custom.yaml
  if payload['defaults'].is_a?(Hash)
    df = payload['defaults']
    df_path = File.join(rime_dir, 'default.custom.yaml')
    if File.exist?(df_path)
      df_content = File.read(df_path, encoding: 'UTF-8')
      df_content = patch_default_custom(df_content, df)
      atomic_write_yaml(df_path, df_content)
    end
  end

  { ok: true, backupId: backup_id }
end

def restore_backup(rime_dir, backup_id)
  raise 'Invalid backup id' unless backup_id && backup_id.match?(/\A[0-9\-]+\z/)
  bdir = File.join(rime_dir, 'tools', 'RimeControl', 'backups', backup_id)
  raise "Backup not found: #{backup_id}" unless Dir.exist?(bdir)
  %w[squirrel.custom.yaml default.custom.yaml liur.custom.yaml].each do |fname|
    src = File.join(bdir, fname)
    FileUtils.cp(src, File.join(rime_dir, fname)) if File.exist?(src)
  end
  { ok: true, restored: backup_id }
end

def load_preset_defaults
  candidates = [
    File.join(File.dirname(__FILE__), 'preset_themes_defaults.json'),
    File.expand_path('~/Library/Rime/tools/RimeControl/Scripts/preset_themes_defaults.json')
  ]
  path = candidates.find { |p| File.exist?(p) }
  raise 'preset_themes_defaults.json not found' unless path
  JSON.parse(File.read(path, encoding: 'UTF-8'))
end

def reset_theme_to_default(rime_dir, theme_id)
  presets = load_preset_defaults
  preset = presets[theme_id]
  raise "未找到主题 #{theme_id} 的默认预设" unless preset.is_a?(Hash)

  backup_id = backup_configs(rime_dir)
  sq_path = File.join(rime_dir, 'squirrel.custom.yaml')
  sq_content = File.read(sq_path, encoding: 'UTF-8')
  sq_content = upsert_scheme_keys(sq_content, theme_id, preset)

  # Also sync global style/* keys if this theme is currently the active light scheme
  sq_parsed = load_yaml_safe(sq_path)
  active_light = sq_parsed.dig('patch', 'style/color_scheme')
  if active_light.to_s == theme_id.to_s
    global_map = {}
    %w[candidate_list_layout inline_preedit candidate_format font_face font_point label_font_point corner_radius hilited_corner_radius border_height border_width shadow_size translucency show_paging].each do |k|
      global_map["style/#{k}"] = preset[k] if preset.key?(k)
    end
    sq_content = upsert_patch_keys(sq_content, global_map)
  end

  atomic_write_yaml(sq_path, sq_content)
  { ok: true, backupId: backup_id, restored: theme_id }
end

def reset_all_themes_to_default(rime_dir)
  presets = load_preset_defaults
  backup_id = backup_configs(rime_dir)
  sq_path = File.join(rime_dir, 'squirrel.custom.yaml')
  sq_content = File.read(sq_path, encoding: 'UTF-8')

  presets.each do |tid, preset|
    next unless preset.is_a?(Hash)
    sq_content = upsert_scheme_keys(sq_content, tid, preset)
  end

  sq_parsed = load_yaml_safe(sq_path)
  active_light = sq_parsed.dig('patch', 'style/color_scheme').to_s
  if presets[active_light].is_a?(Hash)
    global_map = {}
    %w[candidate_list_layout inline_preedit candidate_format font_face font_point label_font_point corner_radius hilited_corner_radius border_height border_width shadow_size translucency show_paging].each do |k|
      global_map["style/#{k}"] = presets[active_light][k] if presets[active_light].key?(k)
    end
    sq_content = upsert_patch_keys(sq_content, global_map)
  end

  atomic_write_yaml(sq_path, sq_content)
  { ok: true, backupId: backup_id, restored: 'all' }
end

begin
  case cmd
  when 'read'
    puts JSON.generate(read_state(rime_dir))
  when 'write'
    payload = JSON.parse(STDIN.read)
    puts JSON.generate(write_state(rime_dir, payload))
  when 'restore'
    puts JSON.generate(restore_backup(rime_dir, ARGV[2]))
  when 'reset_theme'
    puts JSON.generate(reset_theme_to_default(rime_dir, ARGV[2]))
  when 'reset_all_themes'
    puts JSON.generate(reset_all_themes_to_default(rime_dir))
  else
    STDERR.puts "Usage: rime_config_bridge.rb [read|write|restore|reset_theme|reset_all_themes] <rime_dir> [arg]"
    exit 1
  end
rescue => e
  STDERR.puts e.message
  puts JSON.generate({ ok: false, error: e.message })
  exit 1
end
