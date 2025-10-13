# Модельная структура приложения

## Обзор

В приложении HR-системы используются следующие основные модели:

- `Employee` — представление сотрудника
- `Group` — представление группы сотрудников
- `GroupMembership` — связь сотрудника с группой
- `ReportingRelationship` — иерархия отчетности между сущностями
- `Supervisorable` — модуль, обеспечивающий функциональность супервизора

## Подробное описание моделей

### Employee (Сотрудник)

Основной моделью в системе является `Employee`, представляющая сотрудника компании. 

Особенности:
- Включает модуль `Supervisorable`
- Может быть как субординатом (подчиненным), так и супервизором (начальником)
- Принадлежит одной или нескольким группам через `GroupMembership`

Связи:
```
has_many :reporting_relationships_as_subordinate # Отношения, где сотрудник является подчиненным
has_many :supervising_employees,                 # Сотрудники, которые являются его супервизорами
         through: :reporting_relationships_as_subordinate,
         source: :supervisor,
         source_type: 'Employee'

has_many :supervising_groups,                   # Группы, которые являются его супервизорами
         through: :reporting_relationships_as_subordinate,
         source: :supervisor,
         source_type: 'Group'

has_many :reporting_relationships_as_supervisor,# Отношения, где сотрудник является супервизором
         as: :supervisor,
         class_name: 'ReportingRelationship'

has_many :subordinates,                         # Подчиненные сотрудники
         through: :reporting_relationships_as_supervisor,
         source: :subordinate

has_many :group_memberships                     # Принадлежность к группам
has_many :groups, through: :group_memberships  # Группы, к которым принадлежит
```

### Group (Группа)

Модель `Group` представляет собой объединение сотрудников. Может выступать в роли супервизора, как и сотрудник.

Особенности:
- Включает модуль `Supervisorable`
- Связана с несколькими сотрудниками через `GroupMembership`

Связи:
```
has_many :group_memberships                     # Принадлежности к группе
has_many :employees, through: :group_memberships # Сотрудники группы

has_many :reporting_relationships_as_supervisor,# Отношения, где группа является супервизором
         as: :supervisor,
         class_name: "ReportingRelationship",
         dependent: :destroy

has_many :subordinates,                         # Подчиненные сотрудники
         through: :reporting_relationships_as_supervisor,
         source: :subordinate
```

### GroupMembership (Принадлежность к группе)

Промежуточная модель, реализующая связь "многие ко многим" между `Employee` и `Group`.

Атрибуты:
- `employee` — ссылка на сотрудника
- `group` — ссылка на группу
- `role` — роль сотрудника в группе

Связи:
```
belongs_to :employee                             # Сотрудник
belongs_to :group                               # Группа
```

### ReportingRelationship (Отношение отчетности)

Модель, реализующая иерархию отчетности в организации. Использует полиморфную связь, позволяя сущностям типа `Employee` или `Group` выступать в роли супервизоров.

Атрибуты:
- `subordinate` — подчиненный (всегда `Employee`)
- `supervisor` — супервизор (может быть `Employee` или `Group`)
- `connection_type` — тип связи

Связи:
```
belongs_to :subordinate, class_name: 'Employee' # Подчиненный (всегда сотрудник)
belongs_to :supervisor, polymorphic: true      # Супервизор (может быть сотрудником или группой)
```

### Supervisorable (Модуль супервизора)

Модуль, включаемый в модели, которые могут выступать в роли супервизоров. Обеспечивает общую функциональность для `Employee` и `Group`.

Функциональность:
```
has_many :reporting_relationships_as_supervisor,
         as: :supervisor,
         class_name: 'ReportingRelationship',
         dependent: :destroy

def all_subordinates
  reporting_relationships_as_supervisor.includes(:subordinate).map(&:subordinate)
end
```

## Архитектурные особенности

1. **Полиморфные связи**: `ReportingRelationship` использует полиморфную связь для супервизоров, позволяя как сотрудникам, так и группам выступать в этой роли.

2. **Модуль Supervisorable**: Обеспечивает одинаковую функциональность супервизоров для разных типов сущностей (сотрудников и групп).

3. **Иерархия отчетности**: Система позволяет строить сложные иерархии, где супервизором может быть как отдельный сотрудник, так и группа сотрудников.

4. **Роли в группах**: Через модель `GroupMembership` можно задавать разные роли сотрудников в рамках одной группы.

## Возможные сценарии использования

1. Один сотрудник подчиняется другому сотруднику (обычная иерархия)
2. Сотрудник подчиняется группе (например, когда ответственность разделяют несколько менеджеров)
3. Группа подчиняется сотруднику (управление отделом)
4. Группа подчиняется другой группе (например, подразделение подчиняется департаменту)
5. Один сотрудник принадлежит нескольким группам (например, проектные команды)