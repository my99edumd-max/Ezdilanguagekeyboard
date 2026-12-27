import UIKit

final class KeyboardViewController: UIInputViewController {
    private var data: [String: Any] = [:]
    private var isEmoji = false
    private var emojiCategory = 0
    private var symbolPage = 0
    private var root = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        loadLayout()
        build()
    }

    private func loadLayout() {
        if let url = Bundle.main.url(forResource: "default-layout", withExtension: "json"),
           let bytes = try? Data(contentsOf: url),
           let obj = try? JSONSerialization.jsonObject(with: bytes) as? [String: Any] {
            data = obj
        }
    }

    private var rows: [[String]] { data["baseRows"] as? [[String]] ?? [] }
    private var marks: [String] { data["marks"] as? [String] ?? ["𐺫","𐺬","𐺭"] }

    private func build() {
        view.subviews.forEach { $0.removeFromSuperview() }
        root = UIStackView()
        root.axis = .vertical
        root.spacing = 7
        root.distribution = .fillEqually
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)
        NSLayoutConstraint.activate([
            root.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            root.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            root.topAnchor.constraint(equalTo: view.topAnchor, constant: 6),
            root.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6)
        ])
        if isEmoji { emojiBoard(); return }
        if symbolPage > 0 { symbolsBoard(); return }

        root.addArrangedSubview(makeRow(["123","🌐","😊","◌"].map { item in
            button(item) { [weak self] in
                guard let self else { return }
                if item == "123" { self.symbolPage = 1; self.build() }
                else if item == "🌐" { self.advanceToNextInputMode() }
                else if item == "😊" { self.isEmoji = true; self.build() }
                else { self.showChoices(self.marks) }
            }
        }))
        for row in rows {
            root.addArrangedSubview(makeRow(row.map { char in
                let b = button(char) { [weak self] in self?.textDocumentProxy.insertText(char) }
                let hold = UILongPressGestureRecognizer(target: self, action: #selector(letterHold(_:)))
                b.addGestureRecognizer(hold)
                b.accessibilityLabel = char
                return b
            }))
        }
        let punctuation = button("!?.,") { [weak self] in self?.textDocumentProxy.insertText(",") }
        let punctHold = UILongPressGestureRecognizer(target: self, action: #selector(punctuationHold(_:)))
        punctuation.addGestureRecognizer(punctHold)
        let space = button("space") { [weak self] in
            guard let self else { return }
            if (self.textDocumentProxy.documentContextBeforeInput ?? "").hasSuffix(",") {
                self.textDocumentProxy.deleteBackward()
                self.textDocumentProxy.insertText(". ")
            } else { self.textDocumentProxy.insertText(" ") }
        }
        let delete = button("⌫") { [weak self] in self?.textDocumentProxy.deleteBackward() }
        let deleteHold = UILongPressGestureRecognizer(target: self, action: #selector(deleteHold(_:)))
        delete.addGestureRecognizer(deleteHold)
        root.addArrangedSubview(makeRow([button("123") { [weak self] in self?.symbolPage = 1; self?.build() },
                                          button("😊") { [weak self] in self?.isEmoji = true; self?.build() },
                                          punctuation,
                                          button("◌") { [weak self] in self?.showChoices(self?.marks ?? []) },
                                          space, delete,
                                          button("return") { [weak self] in self?.textDocumentProxy.insertText("\n") }]))
    }

    private func makeRow(_ items: [UIView]) -> UIStackView {
        let s = UIStackView(arrangedSubviews: items)
        s.axis = .horizontal; s.spacing = 4; s.distribution = .fillEqually
        return s
    }

    private func button(_ title: String, action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 20)
        b.setTitleColor(.label, for: .normal)
        b.backgroundColor = .white
        b.layer.cornerRadius = 5
        b.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return b
    }

    @objc private func letterHold(_ g: UILongPressGestureRecognizer) {
        guard g.state == .began else { return }
        // Alternate forms are available from the marks/alternate chooser in this prepared starter.
        let pool = data["alternatePool"] as? [String] ?? []
        showChoices(pool)
    }
    @objc private func punctuationHold(_ g: UILongPressGestureRecognizer) {
        guard g.state == .began else { return }
        showChoices(data["punctuation"] as? [String] ?? [])
    }
    @objc private func deleteHold(_ g: UILongPressGestureRecognizer) {
        guard g.state == .began else { return }
        for _ in 0..<12 { textDocumentProxy.deleteBackward() }
    }

    private func showChoices(_ choices: [String]) {
        let panel = UIStackView()
        panel.axis = .horizontal; panel.spacing = 4; panel.distribution = .fillEqually
        panel.backgroundColor = .secondarySystemBackground
        for c in choices {
            let b = button(c) { [weak self, weak panel] in
                self?.textDocumentProxy.insertText(c)
                panel?.removeFromSuperview()
            }
            panel.addArrangedSubview(b)
        }
        panel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(panel)
        NSLayoutConstraint.activate([
            panel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panel.bottomAnchor.constraint(equalTo: root.topAnchor, constant: -3),
            panel.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, constant: -8),
            panel.heightAnchor.constraint(equalToConstant: 42)
        ])
    }

    private func symbolsBoard() {
        let page1 = [["1","2","3","4","5","6","7","8","9","0"],
                     ["@","#","$","%","&","-","+","(",")","/"],
                     ["*","\"","' ",":",";","!","?","=","_"],
                     ["ABC","#+=","🌐","😊","space","⌫","return"]]
        for line in page1 {
            root.addArrangedSubview(makeRow(line.map { item in
                button(item) { [weak self] in
                    guard let self else { return }
                    switch item {
                    case "ABC": self.symbolPage = 0; self.build()
                    case "#+=": self.symbolPage = 2; self.build()
                    case "🌐": self.advanceToNextInputMode()
                    case "😊": self.isEmoji = true; self.build()
                    case "space": self.textDocumentProxy.insertText(" ")
                    case "⌫": self.textDocumentProxy.deleteBackward()
                    case "return": self.textDocumentProxy.insertText("\n")
                    default: self.textDocumentProxy.insertText(item)
                    }
                }
            }))
        }
    }

    private func emojiBoard() {
        let groups = [["😀","😃","😄","😁","😆","😅","😂","🤣","🥲","😊","😇","🙂","🙃","😉","😍","🥰","😘","😋","😎","🤩","🥳","😭","😡","🤔","🤗","🙏","👏","👍","👎","❤️","💔","🔥","✨","🎉","🌹","🌞"],
                      ["👋","🤚","🖐️","✋","👌","🤌","✌️","🤞","🤟","🤘","🤙","👈","👉","👆","👇","✊","👊","👏","🙌","🤝","💪"],
                      ["🐶","🐱","🐭","🐹","🐰","🦊","🐻","🐼","🐨","🐯","🦁","🐮","🐷","🐸","🐵","🦄","🐔","🦅","🦉","🦋","🐢","🐬"],
                      ["🍏","🍎","🍐","🍊","🍋","🍌","🍉","🍇","🍓","🫐","🍒","🍑","🥭","🍍","🥥","🥝","🍅","🥑","🥦","🥕","🌽","🍞","🧀","🍕","🍔","🍟"]]
        root.addArrangedSubview(makeRow([button("ABC") { [weak self] in self?.isEmoji = false; self?.build() },
                                         button("◷") { [weak self] in self?.emojiCategory = 0; self?.build() },
                                         button("☺") { [weak self] in self?.emojiCategory = 0; self?.build() },
                                         button("🐾") { [weak self] in self?.emojiCategory = 2; self?.build() },
                                         button("🍎") { [weak self] in self?.emojiCategory = 3; self?.build() }]))
        let selected = groups[min(max(0, emojiCategory), groups.count - 1)]
        for chunkStart in stride(from: 0, to: min(selected.count, 32), by: 8) {
            let chunk = Array(selected[chunkStart..<min(chunkStart + 8, selected.count)])
            root.addArrangedSubview(makeRow(chunk.map { e in button(e) { [weak self] in self?.textDocumentProxy.insertText(e) } }))
        }
        root.addArrangedSubview(makeRow([button("🌐") { [weak self] in self?.advanceToNextInputMode() },
                                         button("space") { [weak self] in self?.textDocumentProxy.insertText(" ") },
                                         button("return") { [weak self] in self?.textDocumentProxy.insertText("\n") }]))
    }
}
