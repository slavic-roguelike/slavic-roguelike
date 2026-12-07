## ВСЕ числа игры в одном месте. Меняйте здесь, остальной код читает отсюда.
## Расстояния — в пикселях логического экрана 960×540, время — в секундах.
class_name Balance

# --- Арена и камера ---
const ARENA_SIZE := Vector2(1920, 1080)  # 2×2 экрана
const BORDER_THICKNESS := 72.0            # боковые и нижняя кромки
const BORDER_TOP := 170.0                # шире, чтобы герой не заходил под интерфейс
const CAMERA_FOLLOW_SPEED := 7.0         # меньше — больше задержка

# --- Вылазка ---
const RUN_ARENA_ENEMIES: Array[int] = [4, 6, 8]  # Шишиг на каждой арене; длина — число арен
const EXIT_TRIGGER_Y := 110.0            # дошёл по проходу до этой высоты — следующая арена
const LOOT_SIZE := 12.0
const LOOT_PICKUP_RADIUS := 30.0
const LOOT_PICKUP_DELAY := 0.35          # чтобы выпавшее успели увидеть
const RETURN_STONE_RADIUS := 52.0

# --- Тряска камеры (смещение в пикселях, время в секундах) ---
const SHAKE_HIT := 3.0                   # герой попал по врагу
const SHAKE_HIT_TIME := 0.10
const SHAKE_HURT := 7.0                  # герой получил урон
const SHAKE_HURT_TIME := 0.22

# --- Герой ---
const HERO_HEALTH := 100
const HERO_SPEED := 220.0
const HERO_RADIUS := 14.0
const HERO_SIDE_MARGIN := 16.0           # запас у боковых стен под ширину спрайта
const HERO_SPRITE_SCALE := 1.5           # высота ~95 px; на 720p и 1080p пиксели ровные
const HERO_HURT_INVULNERABILITY := 0.6   # неуязвимость после полученного урона
const HERO_KNOCKBACK := 260.0

# --- Рывок ---
const DASH_CHARGES := 2
const DASH_RECHARGE := 1.0               # на каждый заряд отдельно
const DASH_SPEED := 720.0
const DASH_TIME := 0.16                  # во время рывка герой неуязвим

const DASH_TRAIL_STEP := 0.03            # как часто оставлять «призрак»
const DASH_TRAIL_LIFE := 0.20            # за сколько он гаснет

# --- Ближняя атака ---
const ATTACK_DAMAGE := 12
const ATTACK_WINDUP := 0.07
const ATTACK_ACTIVE := 0.10
const ATTACK_RECOVERY := 0.15
const ATTACK_REACH := 34.0               # от центра героя до центра хитбокса
const ATTACK_HITBOX := Vector2(48, 60)   # глубина × ширина
const ATTACK_MOVE_FACTOR := 0.3          # скорость во время удара
const ATTACK_BUFFER := 0.15              # запоминание раннего нажатия

# --- Шишига ---
const SHISHIGA_HEALTH := 30
const SHISHIGA_SPEED := 125.0
const SHISHIGA_RADIUS := 18.0
const SHISHIGA_SPRITE_SCALE := 0.68       # высота ~41 px — 1,3/3 роста героя
const SHISHIGA_DAMAGE := 10
const SHISHIGA_LEAP_RANGE := 130.0       # с какой дистанции прыгает
const SHISHIGA_LEAP_WINDUP := 0.45       # присед перед прыжком — время увернуться
const SHISHIGA_LEAP_TIME := 0.35
const SHISHIGA_LEAP_SPEED := 430.0
const SHISHIGA_LEAP_HEIGHT := 36.0       # только картинка
const SHISHIGA_RECOVERY := 0.6
const SHISHIGA_HURT_STUN := 0.25
const SHISHIGA_KNOCKBACK := 300.0
const SHISHIGA_SPAWN_DELAY := 0.8        # пауза в начале арены
