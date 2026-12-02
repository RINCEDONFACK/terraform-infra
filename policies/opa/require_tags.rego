# Every taggable resource carries the cost and ownership tags (set once by root.hcl default_tags).
package terraform.require_tags

import rego.v1

required := {"Project", "Environment", "ManagedBy", "Owner", "CostCenter"}

deny contains msg if {
	some rc in input.resource_changes
	some action in rc.change.actions
	action in {"create", "update"}
	tags := rc.change.after.tags_all
	is_object(tags)
	missing := required - {key | some key, _ in tags}
	count(missing) > 0
	msg := sprintf("%s is missing tags %v", [rc.address, sort(missing)])
}
