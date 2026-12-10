import SwiftUI
import Calagopus

// Event names & properties follow Calagopus panel (backend/src) and Wings (application/src/server/activity.rs)
extension LogCardEvent {
    func eventProp(_ called: String) -> String {
        optionalProp(called) ?? "???"
    }

    /// Returns `nil` for missing, `null`, empty strings and empty arrays
    func optionalProp(_ called: String) -> String? {
        guard let value = log.properties[called] else {
            return nil
        }

        switch value {
        case .none:
            return nil

        case .array(let items):
            return items.isEmpty ? nil : items.joined(separator: ", ")

        case .string(let string):
            return string.isEmpty ? nil : string

        default:
            return value.description
        }
    }

    func flagProp(_ called: String) -> Bool? {
        switch log.properties[called] {
        case .bool(let value):
            value

        case .int(let value):
            value != 0

        case .string(let value):
            Bool(value)

        default:
            nil
        }
    }

    func directory() -> String {
        optionalProp("directory") ?? "/"
    }

    func allocation() -> String {
        let host = optionalProp("ip_alias") ?? eventProp("ip")

        guard let port = optionalProp("port") else {
            return host
        }

        return host + ":" + port
    }

    func coreVersion() -> String {
        let version = eventProp("version")
        let build = eventProp("build")
        let type = eventProp("type")
        let deletefiles = eventProp("deletefiles")

        return "\(type) \(version) \(build) (delete files: \(deletefiles))"
    }

    var eventDescription: LocalizedStringKey {
        switch log.event {
            // Power
        case "server:power.action":
            powerDescription(eventProp("action"))

        case "server:power.start":
            powerDescription("start")

        case "server:power.stop":
            powerDescription("stop")

        case "server:power.restart":
            powerDescription("restart")

        case "server:power.kill":
            powerDescription("kill")

        case "server:crash.detected":
            if flagProp("oom_killed") == true {
                "The server ran out of memory and crashed"
            } else if let exitCode = optionalProp("exit_code") {
                "The server crashed with exit code \"**`\(exitCode)`**\""
            } else {
                "The server crashed"
            }

        case "server:crash.delete":
            "Deleted a crash report"

            // Console
        case "server:console.command":
            "Executed \"**`\(eventProp("command"))`**\" on the server"

            // Server
        case "server:create":
            "Created the server"

        case "server:update":
            "Updated the server configuration"

        case "server:delete":
            "Deleted the server"

        case "server:transfer":
            "Started a server transfer"

        case "server:abort-transfer":
            "Aborted the server transfer"

        case "server:clear-state":
            "Cleared the server state"

            // Settings
        case "server:settings.rename":
            "Renamed the server to \"**`\(eventProp("name"))`**\""

        case "server:settings.timezone":
            "Changed the server timezone to \"**`\(eventProp("timezone"))`**\""

        case "server:settings.auto-kill":
            if flagProp("enabled") == true {
                "Enabled auto-kill after \"**`\(eventProp("seconds"))`**\" seconds"
            } else {
                "Disabled auto-kill"
            }

        case "server:settings.auto-start":
            "Changed the auto-start behavior to \"**`\(eventProp("auto_start_behavior"))`**\""

        case "server:settings.install":
            "Reinstalled server"

        case "server:settings.abort-install":
            "Aborted the server installation"

        case "server:settings.unlock-install":
            "Unlocked the server installation"

        case "server:settings.trash":
            "Updated the trash settings"

            // Startup
        case "server:startup.command":
            "Changed the startup command to \"**`\(eventProp("command"))`**\""

        case "server:startup.docker-image":
            "Changed the Docker image to \"**`\(eventProp("image"))`**\""

        case "server:startup.variables", "server:variables.update":
            "Updated the startup variables"

            // Allocations
        case "server:allocation.create":
            "Added \"**`\(allocation())`**\" to the server"

        case "server:allocation.delete":
            "Deleted the \"**`\(allocation())`**\" allocation"

        case "server:allocation.update":
            if flagProp("primary") == true {
                "Set \"**`\(allocation())`**\" as the primary server allocation"
            } else {
                "Updated the \"**`\(allocation())`**\" allocation"
            }

        case "server:allocation.reassign":
            "Reassigned the server allocations"

            // Firewall
        case "server:firewall.update":
            "Updated the firewall rules"

            // Backups
        case "server:backup.create", "server:database-backup.create":
            "Started a new backup \"**`\(eventProp("name"))`**\""

        case "server:backup.complete", "server:database-backup.complete":
            "Marked the \"**`\(eventProp("name"))`**\" backup as complete"

        case "server:backup.fail", "server:database-backup.fail":
            "The \"**`\(eventProp("name"))`**\" backup failed"

        case "server:backup.abort", "server:database-backup.abort":
            "Aborted the \"**`\(eventProp("name"))`**\" backup"

        case "server:backup.update", "server:database-backup.update":
            "Updated the \"**`\(eventProp("name"))`**\" backup"

        case "server:backup.delete", "server:database-backup.delete":
            if optionalProp("source") == "eviction" {
                "Deleted the \"**`\(eventProp("name"))`**\" backup per the backup policy"
            } else {
                "Deleted the \"**`\(eventProp("name"))`**\" backup"
            }

        case "server:backup.delete-failed", "server:backup.retry-failed-deletions", "server:database-backup.delete-failed":
            "Retried failed backup deletions"

        case "server:backup.download", "server:database-backup.download":
            "Downloaded the \"**`\(eventProp("name"))`**\" backup"

        case "server:backup.export", "server:database-backup.export":
            "Exported the \"**`\(eventProp("name"))`**\" backup to \"**`\(eventProp("path"))`**\""

        case "server:backup.restore", "server:database-backup.restore":
            "Started restoring the \"**`\(eventProp("name"))`**\" backup"

        case "server:backup.restore-completed", "server:database-backup.restore-completed":
            "Completed restoration of the \"**`\(eventProp("name"))`**\" backup"

        case "server:backup.restore-failed", "server:database-backup.restore-failed":
            "Failed to restore the \"**`\(eventProp("name"))`**\" backup"

        case "server:backup.abort-restore":
            "Aborted the backup restoration"

        case "server:backup.unlock-restore":
            "Unlocked the backup restoration"

            // Databases
        case "server:database.create":
            "Created new database \"**`\(eventProp("name"))`**\""

        case "server:database.delete":
            "Deleted database \"**`\(eventProp("name"))`**\""

        case "server:database.rotate-password":
            "Password rotated for database \"**`\(eventProp("name"))`**\""

        case "server:database.recreate":
            "Recreated database \"**`\(eventProp("name"))`**\""

        case "server:database.update":
            "Updated database \"**`\(eventProp("name"))`**\""

            // Files
        case "server:file.uploaded":
            "Uploaded \"**`\(eventProp("files"))`**\" to \"**`\(directory())`**\""

        case "server:file.read-content":
            if let query = optionalProp("query") {
                "Searched for \"**`\(query)`**\" in \"**`\(directory())`**\""
            } else {
                "Viewed the contents of \"**`\(eventProp("file"))`**\""
            }

        case "server:file.write":
            "Wrote new content to \"**`\(eventProp("file"))`**\""

        case "server:file.patch":
            "Edited \"**`\(eventProp("file"))`**\""

        case "server:file.copy":
            "Created a copy of \"**`\(optionalProp("path") ?? eventProp("file"))`**\""

        case "server:file.copy-many":
            "Copied \"**`\(eventProp("files"))`**\" in \"**`\(directory())`**\""

        case "server:file.copy-remote":
            "Copied \"**`\(eventProp("files"))`**\" to another server"

        case "server:file.create-directory":
            "Created the \"**`\(eventProp("name"))`**\" directory in \"**`\(directory())`**\""

        case "server:file.create-symlink":
            "Created a symlink \"**`\(eventProp("link"))`**\" to \"**`\(eventProp("target"))`**\""

        case "server:file.compress":
            "Compressed \"**`\(eventProp("files"))`**\" in \"**`\(directory())`**\""

        case "server:file.decompress":
            "Decompressed \"**`\(eventProp("file"))`**\" in \"**`\(directory())`**\""

        case "server:file.rename":
            "Renamed files in \"**`\(directory())`**\""

        case "server:file.chmod":
            "Changed the permissions of \"**`\(eventProp("files"))`**\""

        case "server:file.delete":
            "Deleted \"**`\(eventProp("files"))`**\""

        case "server:file.download":
            "Downloaded \"**`\(eventProp("files"))`**\""

        case "server:file.pull":
            "Downloaded a file from \"**`\(eventProp("url"))`**\" to \"**`\(directory())`**\""

        case "server:file.sqlite-query":
            "Ran an SQLite query on \"**`\(eventProp("file"))`**\""

        case "server:file.operation.cancel":
            "Cancelled a file operation"

            // Trash
        case "server:file.trash":
            "Moved \"**`\(eventProp("files"))`**\" to the trash"

        case "server:file.trash.restore", "server:file.trash.return":
            "Restored files from the trash"

        case "server:file.trash.delete":
            "Permanently deleted files from the trash"

        case "server:file.trash.empty":
            "Emptied the trash"

        case "server:file.trash.purge":
            "Purged \"**`\(eventProp("count"))`**\" expired items from the trash"

            // SFTP
        case "server:sftp.login":
            "Logged in via SFTP"

        case "server:sftp.read":
            "Read \"**`\(eventProp("files"))`**\" via SFTP"

        case "server:sftp.write":
            "Wrote to \"**`\(eventProp("files"))`**\" via SFTP"

        case "server:sftp.create":
            "Created \"**`\(eventProp("files"))`**\" via SFTP"

        case "server:sftp.create-directory":
            "Created the \"**`\(eventProp("files"))`**\" directory via SFTP"

        case "server:sftp.rename":
            "Renamed files via SFTP"

        case "server:sftp.delete":
            "Deleted \"**`\(eventProp("files"))`**\" via SFTP"

            // Schedules
        case "server:schedule.create":
            "Created \"**`\(eventProp("name"))`**\" schedule"

        case "server:schedule.update":
            "Updated \"**`\(eventProp("name"))`**\" schedule"

        case "server:schedule.delete":
            "Deleted the \"**`\(eventProp("name"))`**\" schedule"

        case "server:schedule.duplicate":
            "Duplicated the \"**`\(optionalProp("source_name") ?? eventProp("name"))`**\" schedule"

        case "server:schedule.import":
            "Imported the \"**`\(eventProp("name"))`**\" schedule"

        case "server:schedule.trigger":
            "Triggered the \"**`\(eventProp("name"))`**\" schedule"

        case "server:schedule.abort":
            "Aborted the \"**`\(eventProp("name"))`**\" schedule"

        case "server:schedule.step.create":
            "Added a schedule step"

        case "server:schedule.step.update":
            "Updated a schedule step"

        case "server:schedule.step.delete":
            "Deleted a schedule step"

        case "server:schedule.step.duplicate":
            "Duplicated a schedule step"

        case "server:schedule.step.update-order":
            "Reordered the schedule steps"

        case "server:schedule.http-request":
            "Sent a \"**`\(eventProp("method"))`**\" request to \"**`\(eventProp("host"))`**\""

            // Subusers
        case "server:subuser.create":
            "Added \"**`\(eventProp("email"))`**\" as a subuser"

        case "server:subuser.update":
            "Updated the subuser permissions for \"**`\(eventProp("email"))`**\" as a subuser"

        case "server:subuser.delete":
            "Removed \"**`\(eventProp("email"))`**\" as a subuser"

            // Bisquit extensions
        case "server:modpack.install":
            "Installed modpack ID \"**`\(eventProp("modpack_id"))`**\", version \"**`\(eventProp("modpack_version_id"))`**\" from \"**`\(eventProp("provider"))`**\""

        case "server:version.install":
            "Installed \"**`\(coreVersion())`**\""

        default:
            LocalizedStringKey(log.event)
        }
    }

    private func powerDescription(_ action: String) -> LocalizedStringKey {
        switch action {
        case "start":
            "Started the server"

        case "stop":
            "Stopped the server"

        case "restart":
            "Restarted the server"

        case "kill":
            "Killed the server process"

        default:
            "Sent the \"**`\(action)`**\" power action"
        }
    }
}
