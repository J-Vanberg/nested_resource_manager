@tool
extends Control

var editor_interface: Object
var editor_plugin: EditorPlugin

var current_node: Node
var current_property: String

var source_node: SourceNode
var nodes: Array[ResourceNode]

var resource_dialog: EditorFileDialog

#region built-in_functions
func _ready() -> void:
	# Attach header controls
	%LoadButton.pressed.connect(_on_load_pressed)
	%PropertySelect.item_selected.connect(_on_property_selected)
	%SaveButton.pressed.connect(_on_save_pressed)
	resource_dialog = EditorFileDialog.new()
	resource_dialog.add_filter("*.res")
	resource_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE

	# Copy controls into the graph edit's bar
	var menu: HBoxContainer = %ResourceGraphEditor.get_menu_hbox()
	for child in %ToolbarButtons.get_children():
		menu.add_child(child.duplicate())
	%ToolbarButtons.hide()

#endregion built-in_functions


#region public_functions
#endregion public_functions


#region private_functions
func _on_load_pressed() -> void:
	%PropertySelect.clear()

	var selected_nodes = editor_interface.get_selection().get_selected_nodes()

	if len(selected_nodes) > 1:
		_show_error("Cannot load more than one node!\nEnsure only one node is selected.")
		return
	elif len(selected_nodes) == 0:
		_show_error("No nodes selected!\nSelect a node in the Scene tree before loading.")
		return

	# Retrieve valid properties from the node
	var valid_properties: Array = []
	current_node = selected_nodes[0]
	for property in current_node.get_property_list():
		if property["hint"] != PROPERTY_HINT_RESOURCE_TYPE:
			continue

		if not property["usage"] & PROPERTY_USAGE_EDITOR:
			continue

		var value = current_node.get(property["name"])
		if value and typeof(value) != typeof(Resource):
			continue

		valid_properties.append(property)

	for property in valid_properties:
		$%PropertySelect.add_item(property["name"])

	%PropertySelect.disabled = false


## Creates the initial source node and its first resource node.
## Additional nodes are created recursively via the first resource node.
func _on_property_selected(index: int) -> void:
	current_property = %PropertySelect.get_item_text(index)
	%PropertySelect.disabled = true
	%LoadButton.disabled = true

	source_node = SourceNode.new()
	%ResourceGraphEditor.add_child(source_node)
	source_node.set_source(current_node, current_property)

	# Create first node, this will cascade to create the remaining nodes
	var resource = current_node.get(current_property)
	if not resource:
		return

	var new_node: ResourceNode = ResourceNode.new()
	%ResourceGraphEditor.add_child(new_node)
	nodes.append(new_node)

	new_node.set_resource(resource, %ResourceGraphEditor)

	# Attach initial resource and source node
	%ResourceGraphEditor.connect_node(source_node.name, 0, new_node.name, 0)

	%ResourceGraphEditor.arrange_nodes()

func _on_save_pressed() -> void:
	pass


func _show_error(message: String) -> void:
	$ErrorDialog.dialog_text = message
	$ErrorDialog.show()


func _convert_resource() -> void:
	pass


func _on_settings_button_pressed() -> void:
	%SettingsDialog.popup_centered()


#endregion private_functions

#region public_functions
## Triggered when a node has been selected in the Scene Tree.
func on_node_selected() -> void:
	# TODO
	# Check for changes to the workspace (or has one even been loaded?)
	# Prompt the user to save the current workspace
	# Load the new workspace
	pass


## Triggered when the user left-clicks anywhere in the editor.
func on_left_click() -> void:
	# TODO
	# Close open context menus
	pass


## Triggered when the user right-clicks anywhere in the editor.
func on_right_click() -> void:
	# TODO
	# Close the context menu
	# Determine the context menu to open depending on what the cursor is over
	pass


## Closes the currently open context menu.
func close_context_menu() -> void:
	# TODO
	# Check if there is an open context menu
	# Hide the context menu
	pass


## Opens a context menu for the object underneath the cursor.
func open_context_menu() -> void:
	# TODO
	# Check what type of object the mouse is over
	# Open the relevant context menu
	pass


func load_selected_node() -> void:
	pass


func create_source_node() -> void:
	pass


func create_resource_node() -> void:
	pass


func get_resource_properties() -> void:
	pass


func save_workspace() -> void:
	pass
#endregion public_functions
