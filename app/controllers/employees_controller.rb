class EmployeesController < ApplicationController
  def index
    # Главная страница приложения
    @employees_count = Employee.count
    @groups_count = Group.count
    @relationships_count = ReportingRelationship.count
  end
end
