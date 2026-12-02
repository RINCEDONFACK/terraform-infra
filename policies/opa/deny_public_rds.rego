# A database is never reachable from the internet, never unencrypted, and prod is never deletable by one apply.
package terraform.deny_public_rds

import rego.v1

rds_types := {"aws_db_instance", "aws_rds_cluster"}

changes contains rc if {
	some rc in input.resource_changes
	rc.type in rds_types
	some action in rc.change.actions
	action in {"create", "update"}
}

deny contains msg if {
	some rc in changes
	rc.change.after.publicly_accessible == true
	msg := sprintf("%s is publicly accessible", [rc.address])
}

deny contains msg if {
	some rc in changes
	rc.change.after.storage_encrypted != true
	msg := sprintf("%s storage is not encrypted", [rc.address])
}

deny contains msg if {
	some rc in changes
	rc.change.after.tags_all.Environment == "prod"
	rc.change.after.deletion_protection != true
	msg := sprintf("%s is a prod database without deletion protection", [rc.address])
}
