# Only the public ALB may be reached from the internet, and only on 80/443. Anything else open to 0.0.0.0/0 or ::/0
# (SSH, a database port, an app port) fails the plan.
package terraform.deny_sg_open_to_world

import rego.v1

world := {"0.0.0.0/0", "::/0"}

web_ports := {80, 443}

created_or_updated(rc) if {
	some action in rc.change.actions
	action in {"create", "update"}
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_vpc_security_group_ingress_rule"
	created_or_updated(rc)
	after := rc.change.after
	some cidr in [after.cidr_ipv4, after.cidr_ipv6]
	cidr in world
	not web_rule(after)
	msg := sprintf("%s opens port %v to %s: only 80/443 may face the internet", [rc.address, after.from_port, cidr])
}

# Inline ingress blocks of aws_security_group (the modules never use them, but a hand-written resource might).
deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_security_group"
	created_or_updated(rc)
	some rule in rc.change.after.ingress
	some cidr in array.concat(object.get(rule, "cidr_blocks", []), object.get(rule, "ipv6_cidr_blocks", []))
	cidr in world
	not web_rule(rule)
	msg := sprintf("%s has an inline rule opening port %v to %s", [rc.address, rule.from_port, cidr])
}

web_rule(rule) if {
	rule.from_port == rule.to_port
	rule.from_port in web_ports
}
