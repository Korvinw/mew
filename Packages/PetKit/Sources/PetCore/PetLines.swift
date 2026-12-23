import Foundation

/// Short Russian phrases for the speech bubble. One phrase per line, picked by
/// the deterministic generator stored in `PetState`.
public enum PetLines {
    public static let sit = [
        "Мур?",
        "Я рядом.",
        "Погладь меня!",
        "Слежу за тобой.",
        "Можно я тут посижу?"
    ]

    public static let night = [
        "Тихо... я сторожу.",
        "Ночью лучше спать.",
        "Не шуми, я дремлю."
    ]

    public static let walk = [
        "Топ-топ...",
        "Гуляю по комнате.",
        "Тут всё под контролем.",
        "Хвост трубой!"
    ]

    public static let sleep = [
        "Z-z-z...",
        "Сплю, не буди.",
        "Мурр... во сне рыбка..."
    ]

    public static let work = [
        "Работаем вместе!",
        "Ты справишься.",
        "Я не дам тебе отвлечься.",
        "Ещё чуть-чуть — и перерыв."
    ]

    public static let play = [
        "Ура!",
        "Лови меня!",
        "Мур-мяу!",
        "Кто тут весёлый? Я!"
    ]

    public static let eat = [
        "Ням-ням.",
        "Вкусно!",
        "Спасибо за обед!"
    ]

    public static let petting = [
        "Мур-мур-мур...",
        "Ещё разок!",
        "Вот это приятно!",
        "Я тебя люблю."
    ]

    public static let pettingSleep = [
        "Мурр... (сплю)",
        "Мур-мур...",
        "Ещё пять минуточек..."
    ]

    public static let pettingWork = [
        "Мур-мяу, я работаю!",
        "И тебе продуктивности!",
        "Так, не отвлекаемся!"
    ]

    public static let feeding = [
        "Обед! Спасибо!",
        "Ням-ням!",
        "Мой любимый вкус!"
    ]

    public static let playing = [
        "Лови мячик!",
        "Играем!",
        "Ещё раз!"
    ]

    public static let playingTired = [
        "Я устал, давай потом.",
        "Сил нет, я посплю.",
        "Может, сначала перерыв?"
    ]

    public static let carried = [
        "Ой, подняли!",
        "Я птичка!",
        "Высоко-то как!"
    ]

    public static let putDown = [
        "Люблю, когда носят!",
        "Мягко приземлился.",
        "Ещё раз подними!"
    ]

    public static let wokeUp = [
        "Выспался! Что делаем?",
        "Мяу! Я бодрячок.",
        "Потянулся — и готов!"
    ]

    public static let focusStarted = [
        "Работаем вместе!",
        "Я рядом, начнём!",
        "Фокус — поехали!"
    ]

    public static let breakStarted = [
        "Отдыхаем!",
        "Перерыв — это святое.",
        "Разомнём лапки."
    ]

    public static let restTogether = [
        "Отдыхаем вместе.",
        "Я послежу за временем.",
        "Никуда не спешим."
    ]

    public static let focusDone = [
        "Ура! Помодоро готово. Отдохнём?",
        "Ты молодец! Я горжусь тобой.",
        "Готово! Пора размять лапки."
    ]

    public static let breakDone = [
        "Отдохнули! Готов к новому рывку?",
        "Перерыв закончен. Вперёд!",
        "Свежий как огурчик!"
    ]

    public static let stopped = [
        "Ладно, передохнём.",
        "Ничего, в другой раз.",
        "Я всё равно рядом."
    ]

    public static let greeting = [
        "Ты вернулся! Я скучал.",
        "Ура, ты пришёл!",
        "Я тебя ждал!"
    ]

    public static let lounger = [
        "Лежу, отдыхаю...",
        "Тут так мягко!",
        "Ничего не делаю, и это прекрасно."
    ]

    public static let lie = [
        "Лежу, наблюдаю за тобой.",
        "Вот так полежу...",
        "Мне тут уютно."
    ]

    public static let stretch = [
        "Потяну-у-усь!",
        "Спинка, разогнись!",
        "Хорошо потянуться!"
    ]

    public static let skate = [
        "Вжик — и поехали!",
        "С ветерком!",
        "Смотри, как я умею!"
    ]

    public static let decorateTree = [
        "Повешу шарик вот сюда!",
        "Ёлка почти готова!",
        "Шарик блестит — красота!"
    ]

    public static let gift = [
        "Упакую подарок с бантиком!",
        "Кому бы это подарить?",
        "Коробка, лента — готово!"
    ]

    public static let catchSnow = [
        "Снежинка! Поймал!",
        "Ещё одна летит!",
        "Ловись, снежинка!"
    ]

    public static let garland = [
        "Гирлянда светится!",
        "Ещё один огонёк!",
        "Смотри, как красиво!"
    ]

    public static let snowball = [
        "Лови снежок!",
        "Мой снежок — самый меткий!",
        "Берегись! Летит снежок!"
    ]

    public static let shakeSnow = [
        "Оп! Снег с головы!",
        "Стряхнул снежок!",
        "Ну и снегопад!"
    ]

    public static let warmPaws = [
        "Грею лапки у свечки.",
        "Тепло-о-о...",
        "Лапки в тепле — и я в раю."
    ]

    public static func forActivity(_ activity: PetActivity, rng: inout PetRNG) -> String {
        switch activity {
        case .sit: return rng.pick(sit)
        case .walk: return rng.pick(walk)
        case .sleep: return rng.pick(sleep)
        case .work: return rng.pick(work)
        case .play: return rng.pick(play)
        case .eat: return rng.pick(eat)
        case .lounger: return rng.pick(lounger)
        case .lie: return rng.pick(lie)
        case .stretch: return rng.pick(stretch)
        case .skate: return rng.pick(skate)
        // Seasonal lines come from `seasonal_skills.json`; the arrays are a fallback.
        case .decorateTree: return rng.pick(SeasonalSkills.lines(for: .decorateTree) ?? decorateTree)
        case .gift: return rng.pick(SeasonalSkills.lines(for: .gift) ?? gift)
        case .catchSnow: return rng.pick(SeasonalSkills.lines(for: .catchSnow) ?? catchSnow)
        case .garland: return rng.pick(SeasonalSkills.lines(for: .garland) ?? garland)
        case .snowball: return rng.pick(SeasonalSkills.lines(for: .snowball) ?? snowball)
        case .shakeSnow: return rng.pick(SeasonalSkills.lines(for: .shakeSnow) ?? shakeSnow)
        case .warmPaws: return rng.pick(SeasonalSkills.lines(for: .warmPaws) ?? warmPaws)
        }
    }
}
