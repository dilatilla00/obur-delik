import UIKit
import UserNotifications

/// Oyundan gelen "titresim" mesajlarını iPhone'un dokunsal geri bildirimine çevirir.
enum Titresim {
    private static let hafifU = UIImpactFeedbackGenerator(style: .light)
    private static let ortaU = UIImpactFeedbackGenerator(style: .medium)
    private static let bildirimU = UINotificationFeedbackGenerator()

    static func cal(_ tur: String) {
        switch tur {
        case "hafif": hafifU.impactOccurred(intensity: 0.6)
        case "orta": ortaU.impactOccurred()
        case "basari": bildirimU.notificationOccurred(.success)
        case "hata": bildirimU.notificationOccurred(.error)
        default: break
        }
    }
}

/// "Canların doldu" ve "Günün bölümü hazır" yerel bildirimleri.
/// Oyun her kayıtta durumu gönderir: can (saniye; 0 ise canlar dolu) ve gun (sonraki akşam 19.00'lara kalan saniyeler).
/// İzin yalnızca canlar ilk kez bittiğinde sorulur; günlük hatırlatma ancak izin verildiyse kurulur.
enum Bildirim {
    private static let merkez = UNUserNotificationCenter.current()

    static func guncelle(_ veri: [String: Any]) {
        let can = (veri["can"] as? NSNumber)?.doubleValue ?? 0
        let gun = (veri["gun"] as? [NSNumber])?.map { $0.doubleValue } ?? []
        let canB = veri["canB"] as? String ?? "", canM = veri["canM"] as? String ?? ""
        let gunB = veri["gunB"] as? String ?? "", gunM = veri["gunM"] as? String ?? ""

        merkez.getNotificationSettings { ayar in
            let kur = {
                merkez.removePendingNotificationRequests(withIdentifiers: ["can", "gun0", "gun1", "gun2"])
                if can > 0 { ekle("can", can, canB, canM) }
                for (i, sn) in gun.enumerated() where sn > 0 { ekle("gun\(i)", sn, gunB, gunM) }
            }
            switch ayar.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                kur()
            case .notDetermined where can > 0:
                merkez.requestAuthorization(options: [.alert, .sound, .badge]) { izin, _ in
                    if izin { kur() }
                }
            default:
                break
            }
        }
    }

    private static func ekle(_ kimlik: String, _ saniye: Double, _ baslik: String, _ metin: String) {
        let icerik = UNMutableNotificationContent()
        icerik.title = baslik
        icerik.body = metin
        icerik.sound = .default
        let tetik = UNTimeIntervalNotificationTrigger(timeInterval: max(60, saniye), repeats: false)
        merkez.add(UNNotificationRequest(identifier: kimlik, content: icerik, trigger: tetik))
    }
}
