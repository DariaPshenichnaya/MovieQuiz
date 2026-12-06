import UIKit

final class ResultAlertPresenter {
    func show(in viewController: UIViewController, model: AlertModel) {
        let alert = UIAlertController(
            title: model.title,
            message: model.message,
            preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: model.buttonText, style: .default) { _ in
            model.completion()
        })

        viewController.present(alert, animated: true)
    }
}
