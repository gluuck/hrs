class ModelDiagramsController < ApplicationController
  def show
    diagram_type = params[:type] || 'org_structure' # Default to org_structure

    dot_content = generate_org_structure_dot

    @dot_content = dot_content

    @employees = Employee.all
    @groups = Group.all
    @relationships = ReportingRelationship.all
    @group_memberships = GroupMembership.all

    @diagram_type = diagram_type
    @dot_content_json = @dot_content.to_json
  end

  private

  def generate_org_structure_dot
    dot_string = "digraph OrgStructure {\n"
    dot_string << "  rankdir=TB;\n"
    dot_string << "  node [shape=box, style=\"filled\", fillcolor=\"#e0e0e0\"];\n"

    # Add employees
    Employee.all.each do |emp|
      dot_string << "  \"employee_#{emp.id}\" [label=\"#{emp.name}\n#{emp.position}\"];\n"
    end

    # Add groups
    Group.all.each do |group|
      dot_string << "  \"group_#{group.id}\" [label=\"#{group.name}\n(Group)\", fillcolor=\"#c0e0ff\"];\n"
    end

    # Add reporting relationships
    ReportingRelationship.all.each do |rel|
      subordinate_id = "employee_#{rel.subordinate_id}"
      supervisor_id = "#{rel.supervisor_type.downcase}_#{rel.supervisor_id}"
      dot_string << "  \"#{supervisor_id}\" -> \"#{subordinate_id}\" [label=\"#{rel.connection_type}\"];\n"
    end

    # Add group memberships (employee to group)
    GroupMembership.all.each do |gm|
      employee_id = "employee_#{gm.employee_id}"
      group_id = "group_#{gm.group_id}"
      dot_string << "  \"#{group_id}\" -> \"#{employee_id}\" [label=\"member (#{gm.role})\", style=\"dashed\", color=\"gray\"];\n"
    end

    dot_string << "}\n"
    dot_string
  end
end
