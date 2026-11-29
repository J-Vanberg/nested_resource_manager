@tool
extends ScrollContainer

const PREFIX: String = "addons/nested_resource_manager/"


#region private_functions
func _ready() -> void:
	$VBoxContainer/GridContainer/WorkspaceStoragePath.text = get_script().resource_path.get_base_dir() + "/save_data"

	# Iterate controls to get setting names and default if not present
	for c in get_children():
		if c is Label:
			continue

		var setting_name: String = PREFIX + c.name.to_snake_case()

		if c is OptionButton:
			var control: OptionButton = c

			if ProjectSettings.has_setting(setting_name):
				control.select(ProjectSettings.get_setting(setting_name))
			else:
				_set_setting(control.get_item_text(control.selected), setting_name)

			control.item_selected.connect(_set_setting.bind(setting_name))

		elif c is Button:
			var control: Button = c

			if ProjectSettings.has_setting(setting_name):
				control.button_pressed = ProjectSettings.get_setting(setting_name)
			else:
				_set_setting(control.button_pressed, setting_name)

			control.toggled.connect(_set_setting.bind(setting_name))

		elif c is LineEdit:
			var control: LineEdit = c

			if ProjectSettings.has_setting(setting_name):
				control.text = ProjectSettings.get_setting(setting_name)
			else:
				_set_setting(control.text, setting_name)

			control.text_changed.connect(_set_setting.bind(setting_name))


# Value comes from control event, name is passed in as an additional property.
func _set_setting(setting_value: Variant, setting_name: String) -> void:
	ProjectSettings.set_setting(setting_name, setting_value)


# Storage path only valid when storing in a specific folder or mirroring source
func _on_workspace_storage_mode_item_selected(index: int) -> void:
	if index == 2:
		$VBoxContainer/GridContainer/WorkspaceStoragePath.editable = false
		$VBoxContainer/GridContainer/WorkspaceStoragePath.selecting_enabled = false
	else:
		$VBoxContainer/GridContainer/WorkspaceStoragePath.editable = true
		$VBoxContainer/GridContainer/WorkspaceStoragePath.selecting_enabled = true


# Storage mode of orphans only makes sense when they aren't being discarded
func _on_workspace_discard_orphans_toggled(toggled_on: bool) -> void:
	$VBoxContainer/GridContainer/WorkspaceOrphanStorageMode.disabled = toggled_on

#endregion private_functions
