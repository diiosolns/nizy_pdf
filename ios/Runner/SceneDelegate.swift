import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  /// Another app opened a file while Nizy PDF was closed.
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    DocumentAccess.shared.receive(connectionOptions.urlContexts.first?.url)
    super.scene(scene, willConnectTo: session, options: connectionOptions)
  }

  /// Another app opened a file while Nizy PDF was running.
  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    DocumentAccess.shared.receive(URLContexts.first?.url)
    super.scene(scene, openURLContexts: URLContexts)
  }
}
