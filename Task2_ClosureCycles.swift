// Лабораторна робота №3 (Лекція №5) — Завдання №2
// Reference cycles у замиканнях (Playground)

class Operand {
    // Частина 1, п.1–2
    let number: Int
    var operand: Operand?

    // Частина 1, п.3: closure для обчислення суми 2-х чисел з кількох Operand
    var sumClosure: (() -> Int)?

    // Частина 2, п.1: closure-властивість без параметрів, яку задаємо та виконуємо в init
    var aBlock: (() -> ())? = nil

    /// - Parameter captureWeakly: false — блок захоплює self сильно (цикл),
    ///                            true  — через [weak self] у capture list (без циклу)
    init(number: Int, captureWeakly: Bool = true) {
        self.number = number
        print("Operand init: \(number)")

        if captureWeakly {
            aBlock = { [weak self] in
                print("aBlock (weak): \(self?.number as Any)")
            }
        } else {
            aBlock = {
                print("aBlock (strong): \(self.number)")   // self захоплено сильно
            }
        }
        aBlock?()
    }

    deinit {
        print("Operand deinit: \(number)")
    }
}

// ───────────── Частина 1 ─────────────

// п.4: код, що створює retain cycle
print("--- Частина 1, п.4: retain cycle ---")
do {
    let first = Operand(number: 2)
    let second = Operand(number: 3)
    first.operand = second
    // Замикання зберігається у first і сильно захоплює first → цикл first ↔ closure
    first.sumClosure = {
        return first.number + (first.operand?.number ?? 0)
    }
    print("Сума: \(first.sumClosure!())")          // 5
}
// → deinit не викликано ні для 2, ні для 3 (3 утримується з first)

// п.5: вирішення — capture list [unowned first] (або [weak first])
print("\n--- Частина 1, п.5: виправлено ---")
do {
    let first = Operand(number: 4)
    let second = Operand(number: 6)
    first.operand = second
    first.sumClosure = { [unowned first] in
        return first.number + (first.operand?.number ?? 0)
    }
    print("Сума: \(first.sumClosure!())")          // 10
}
// → Operand deinit: 4, Operand deinit: 6

// ───────────── Частина 2 ─────────────

// п.2–3: створюємо об'єкт і одразу занулюємо — deinit НЕ викликається
print("\n--- Частина 2, п.2–3: strong self у блоці ---")
var leaky: Operand? = Operand(number: 100, captureWeakly: false)
leaky = nil
// → немає "Operand deinit: 100" — блок тримає self, self тримає блок

// п.4: [weak self] у capture list вирішує проблему
print("\n--- Частина 2, п.4: [weak self] ---")
var fixed: Operand? = Operand(number: 200, captureWeakly: true)
fixed = nil
// → Operand deinit: 200
