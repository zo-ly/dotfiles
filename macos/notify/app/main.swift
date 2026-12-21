// AutoFlow.app: the notifier shared by my automation tools (bau-flow, liangyu, the weekly report); called by ../notify.
// Send: open -n -g AutoFlow.app --args <json>, with title / body / group / key / sound / action.
// Click: macOS relaunches the app and hands the click to the delegate, which runs the notification's
// action (an argv) and exits. No dialog and no switch to a regular app: the old liangyu.app did both
// to show the full text, and clicks felt slow.
import AppKit
import UserNotifications

var clicked = false

final class Delegate: NSObject, UNUserNotificationCenterDelegate {
  // Show the banner even while this app is frontmost
  func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification,
                              withCompletionHandler done: @escaping (UNNotificationPresentationOptions) -> Void) {
    done(n.request.content.sound == nil ? [.banner, .list] : [.banner, .list, .sound])
  }

  func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse,
                              withCompletionHandler done: @escaping () -> Void) {
    clicked = true
    let action = r.notification.request.content.userInfo["action"] as? [String] ?? []
    done()
    if r.actionIdentifier == UNNotificationDefaultActionIdentifier, let exe = action.first {
      let p = Process()
      p.executableURL = URL(fileURLWithPath: exe)
      p.arguments = Array(action.dropFirst())
      try? p.run()
      p.waitUntilExit()
    }
    exit(0)
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let center = UNUserNotificationCenter.current()
let delegate = Delegate()
center.delegate = delegate

if let arg = CommandLine.arguments.dropFirst().first,
   let msg = (try? JSONSerialization.jsonObject(with: Data(arg.utf8))) as? [String: Any] {
  center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
    guard granted else { exit(1) }
    let content = UNMutableNotificationContent()
    content.title = msg["title"] as? String ?? ""
    content.body = msg["body"] as? String ?? ""
    if let g = msg["group"] as? String, !g.isEmpty { content.threadIdentifier = g }
    if msg["sound"] as? Bool ?? true { content.sound = .default }
    if let a = msg["action"] as? [String], !a.isEmpty { content.userInfo = ["action": a] }
    // A new notification with the same key replaces the old one
    let id = (msg["key"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? UUID().uuidString
    center.removeDeliveredNotifications(withIdentifiers: [id])
    center.add(UNNotificationRequest(identifier: id, content: content, trigger: nil)) { err in
      exit(err == nil ? 0 : 1)
    }
  }
} else {
  // Launched by a click: wait for the delegate; quit if nothing arrives within 5 seconds
  DispatchQueue.main.asyncAfter(deadline: .now() + 5) { if !clicked { exit(0) } }
}
app.run()
