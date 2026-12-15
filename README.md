# Вузы на карте (iOS)

Карта (MapKit) с метками вузов из `data/vuzy.xlsx`. Нажмите на метку, чтобы открыть карточку с данными из таблицы. Есть поиск и фильтр по ГОСБ.

## Как обновить данные
Замените `data/vuzy.xlsx` (те же колонки) и сделайте push. GitHub Actions пересоберёт IPA.
Необязательно: добавьте колонки «широта» и «долгота», тогда геокодирование по адресу не нужно.

## Как получить IPA
Actions → Build IPA → Run workflow. Готовый файл лежит в Releases (тег `latest`) и в artifacts.
IPA не подписан: установите через AltStore, Sideloadly или TrollStore.

## Локально
`brew install xcodegen && xcodegen generate && open VuzMap.xcodeproj`
