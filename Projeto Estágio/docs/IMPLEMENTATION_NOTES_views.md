# GymApp — Implementation Notes: Views

Registo da sessão de implementação das Views principais (2026-04).
Documenta todos os ficheiros criados/alterados, decisões de arquitetura,
e notas para retomar o trabalho.

---

## 1. Ficheiros criados / alterados

### Foundation

| Ficheiro | Descrição |
|---|---|
| `Utilities/Color+Hex.swift` | Palette completa `gym*` (surfaces, accents, pastels) + aliases retrocompatíveis `accentRed`, `backgroundDark`, etc. |
| `Utilities/DateHelpers.swift` | `startOfWeek`, `greeting`, `computeStreak` (já existia — não alterado). |
| `Utilities/ImageCache.swift` | `NSCache` em memória + disco em `.cachesDirectory/GymAppImageCache` (já existia — não alterado). |

### App

| Ficheiro | Descrição |
|---|---|
| `App/GymAppApp.swift` | `@main` + `ModelContainer` com todos os `@Model` (inclui `RecentSearch`). |
| `App/ContentView.swift` | `ZStack` com `content` em cima e `GymBottomNav` custom no fundo. 4 tabs via `enum GymTab`. |

### Modelos

| Ficheiro | Descrição |
|---|---|
| `Models/WgerModels.swift` | **Não tocado.** Structs da API wger. |
| `Models/LocalModels.swift` | `@Model` SwiftData: `SavedExercise`, `WorkoutRoutine`, `RoutineExercise`, `WorkoutLog`, `Achievement`, `RecentSearch`. |

### Networking

| Ficheiro | Descrição |
|---|---|
| `Networking/WgerAPIClient.swift` | **Não tocado.** Cliente singleton Swift 6 `nonisolated`. |

### ViewModels

| Ficheiro | Descrição |
|---|---|
| `ViewModels/HomeViewModel.swift` | Carrega `fetchExercises` + `fetchCategories` em paralelo; lê `WorkoutLog` do SwiftData para `weekSessions`, `currentStreak`, `totalKcal`. |
| `ViewModels/ExploreViewModel.swift` | Scroll infinito com `currentPage`/`hasMore`; `filterByCategory(_:)` reset + nova query. |
| `ViewModels/SearchViewModel.swift` | Debounced search via `.task(id: query)`; grava `RecentSearch` com cap de 10. |
| `ViewModels/StatsViewModel.swift` | Lê `WorkoutLog` pelo período selecionado; computa `dailyMinutes[7]`. |
| `ViewModels/ProfileViewModel.swift` | Agrega stats + rotinas + achievements + favourites; semeia `defaultAchievements` e atualiza `current`/`unlockedAt`. |

Todos são `@Observable @MainActor`.

### Componentes partilhados

| Ficheiro | Descrição |
|---|---|
| `Views/Components/CachedAsyncImage.swift` | Usa `ImageCache.shared`; placeholder SF Symbol `figure.strengthtraining.traditional`. |
| `Views/Components/ErrorBannerView.swift` | Banner `gymRed` inline com botão Retry. |
| `Views/Components/StatCardView.swift` | Card branco cornerRadius 14, emoji 18pt + value 20pt black + label 9pt gray. Usado em Home/Profile. |
| `Views/Stats/ProgressRingView.swift` | `Circle()` track `#EEEEEE` + `Circle().trim().stroke` com `lineCap: .round`, rotação -90°. Parametriza `size`, `strokeWidth`, `showLabel`. |
| `Views/Explore/CategoryChipView.swift` | Pill 11pt semibold, 5v/12h padding, cornerRadius 20. Active: bg `gymDark` white. Idle: white + border `#E0E0E0`. Aceita `action` closure. |

### Views por tab

| Ficheiro | Descrição |
|---|---|
| `Views/Home/HomeView.swift` | Header (avatar + bell), `WorkoutProgressCard` dark, `TodaysActivityCard` (painel vermelho + lista), `OverallStatusCard` x2 com ProgressRing 34×34. |
| `Views/Home/ExerciseCardView.swift` | Mantido — card alternativo mais detalhado (com chevron). Não usado no layout atual. |
| `Views/Explore/ExploreView.swift` | Bg white. Title "Discover" 24pt .black. 2 `HeroCard` (red + dark) com ghost emoji 52pt @ 0.18. 3 `CollectionCard` pastel com ghost emoji 46pt @ 0.22. Chips + lista paginada abaixo. Push `SearchView` via toolbar magnifyingglass. |
| `Views/Search/SearchView.swift` | Searchbar custom com border 2pt `gymDark` on focus. Chips horizontais. Recent searches (rows brancos com icon cinza 30×30). Results via `ExerciseRowCard`. Debounce 400 ms. |
| `Views/Search/ExerciseRowView.swift` | Mantido — versão plain para eventual `List`. Não usado nas novas Views. |
| `Views/Stats/StatsView.swift` | `VStack` **fixo** (sem ScrollView) sobre `gymDarker #111827`. Header + "75,3 kg" + bar chart 7 colunas + `UnevenRoundedRectangle(topLeading:22, topTrailing:22)` branco preenchendo o resto. |
| `Views/Profile/ProfileView.swift` | Hero card `gymDark` 18 cornerRadius com avatar gradient `gymRed → #764ba2` + 3 stats divididos. This Week (3 StatCardView). My Routines (novo `RoutineCardView` com progress bar horizontal). Achievement banner gradient + strip horizontal. |
| `Views/Profile/RoutineCardView.swift` | Reescrito: ícone pastel 42×42 + nome + meta + progress bar 4pt `scaleEffect(anchor: .leading)` + badge `%`. |
| `Views/Profile/AchievementBadgeView.swift` | Reescrito: tile 52×52 cornerRadius 16 cor sólida + pip 16×16 (`star.fill` unlocked, `lock.fill` locked) a `+4/-4`. Progress bar 3pt por baixo quando locked. |
| `Views/Detail/ExerciseDetailView.swift` | `fetchExerciseInfo(id:)` + hero image com gradiente, muscles/equipment em `FlowLayout`, HTML stripped description. Favorite toggle grava `SavedExercise`. |

---

## 2. Decisões de arquitetura

### 2.1 Bottom nav custom em vez de `TabView`
O spec da CLAUDE.md §7.3 pede um fundo que coincide com a cor do ecrã (gymSurface ou white), icon button 38×38 cornerRadius 11 com fill ativo `gymDark`. O `TabView` nativo do iOS não permite controlar o background por tab nem remover a barra toolbar. Optei por uma implementação custom (`GymBottomNav` em `ContentView.swift`) com `ZStack + HStack`. Custo: não há swipe entre tabs — aceitável para a UX pretendida.

### 2.2 4 tabs, 5 Views — Discover hospeda a Search
Spec lista 4 ícones (`house`, `magnifyingglass`, `chart.bar`, `person`) mas há 5 ecrãs funcionais (Home, Discover, Search, Stats, Profile). `SearchView` é `push`-ada a partir do `ExploreView` via botão toolbar `magnifyingglass`. Isto mantém a barra com 4 slots.

### 2.3 StatsView: VStack fixo em vez de ScrollView
Spec §8 foi explícito ("NÃO ScrollView"). Usa `.frame(maxHeight: .infinity)` no `goalsSheet` para preencher o espaço restante abaixo do gráfico. Ghost padding `.padding(.bottom, -100)` estende o fundo branco até ao bottom nav.

### 2.4 Paleta com aliases retrocompatíveis
Adicionei os tokens `gym*` (preferidos) mas mantive `accentRed`, `backgroundDark`, etc. como `static let = Color.gymRed`. Evita reescrever ViewModels que ainda referenciam os antigos. Novas Views usam apenas `gym*`.

### 2.5 Swift 6 strict concurrency
- Structs da API: `nonisolated ... Sendable`
- `WgerAPIClient`: `final class: Sendable` com métodos `nonisolated func ... async`
- `ImageCache`: `@unchecked Sendable` (NSCache é thread-safe)
- `WgerAPIError`: `LocalizedError` + `Sendable`
- ViewModels: `@Observable @MainActor`
- `FlowLayout`: `nonisolated struct Layout`

### 2.6 ProgressRingView — single source of truth
Uma única componente com parâmetros `size`, `strokeWidth`, `color`, `showLabel`. Usada em Home (50×50), Stats (40×40), Status cards (34×34). Label centrado opcional.

---

## 3. Diagrama de fluxo de dados

```
              ┌────────────────────┐
              │   wger.de REST API │
              └──────────┬─────────┘
                         │ HTTP GET
                         ▼
              ┌────────────────────┐
              │  WgerAPIClient     │  singleton Sendable
              │  (Networking/)     │  async/await only
              └──────────┬─────────┘
                         │ fetchExercises, fetchCategories, ...
                         ▼
         ┌────────────────────────────────┐
         │   ViewModel (@Observable)      │
         │   @MainActor                   │   ← também lê/escreve SwiftData
         │   HomeViewModel / ...          │     via ModelContext
         └───────────────┬────────────────┘
                         │ expõe estado @Observable
                         ▼
         ┌────────────────────────────────┐
         │  View (SwiftUI)                │
         │  .task { await vm.load... }    │
         └───────────────┬────────────────┘
                         │ binds via @State / let vm
                         ▼
                 ┌──────────────┐
                 │  User taps   │  → ViewModel.mutate → View re-renders
                 └──────────────┘

 SwiftData persistence:
  ModelContainer@GymAppApp.swift  ────►  @Environment(\.modelContext)
                                         ▲
                                         │
                       ViewModel lê/escreve via FetchDescriptor<T>
```

---

## 4. Exemplos de uso

### HomeViewModel
```swift
struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ScrollView { /* ... */ }
            .task { await viewModel.loadData(context: modelContext) }
    }
}
```

### ExploreViewModel (scroll infinito)
```swift
ForEach(vm.exercises) { exercise in
    ExerciseRowCard(/* ... */)
        .onAppear {
            if exercise.id == vm.exercises.last?.id {
                Task { await vm.loadNextPage() }
            }
        }
}
```

### SearchViewModel (debounce)
```swift
.task(id: viewModel.query) {
    try? await Task.sleep(nanoseconds: 400_000_000)
    if !viewModel.query.isEmpty { await viewModel.search() }
}
```

### ProgressRingView
```swift
ProgressRingView(progress: 0.65, color: .gymGreen, size: 50, strokeWidth: 5, showLabel: true)
```

### CachedAsyncImage
```swift
CachedAsyncImage(url: URL(string: exerciseInfo.images.first?.image ?? ""))
    .frame(height: 250)
    .clipped()
```

---

## 5. Limitações conhecidas

1. **StatsView com valores hard-coded**: `75,3 kg`, labels `Sep..Mar` e o `activeIndex = 6` estão fixos. O `StatsViewModel` já lê `dailyMinutes` do SwiftData mas o gráfico ainda usa o array `ratios` estático. Próximo passo: ligar `BarColumn` a `viewModel.dailyMinutes` normalizado por `maxDailyMinutes`.

2. **HomeView — "Today's Activity" mock**: os 3 rows do painel branco são hard-coded (`Barbell Squat`, `Bench Press`, `Pull Up`). Idealmente puxados da `WorkoutRoutine` do dia ou de uma rotina marcada como ativa. Falta lógica de "rotina ativa".

3. **Explore usa `Exercise #\(id)`**: o endpoint `/exercise/` não devolve o nome traduzido — só a ID. O nome real vem de `/exerciseinfo/{id}/`. Para mostrar nomes reais na listagem, teríamos de pré-fetchar info por id (caro) ou usar `/exerciseinfo/` paginado (mais lento). Aceitável por agora; o nome real aparece no `ExerciseDetailView`.

4. **Search não atinge o servidor**: a API wger não suporta `?term=`, por isso `SearchViewModel.search()` apenas filtra localmente os primeiros 20 resultados da primeira página. Para search real, seria preciso descarregar mais páginas e filtrar, ou migrar para outra API.

5. **Bottom nav oculta ~80px da parte de baixo** — todas as Views acrescentam `Color.clear.frame(height: 80)` no fim do ScrollView para evitar overlap com a barra custom.

6. **Favorites** (`ProfileView`) mostra `"💪"` + `gymPastelRed` fixos para qualquer `SavedExercise`. Precisa de um mapeamento categoria → emoji/pastel consistente com o usado no Explore.

7. **Achievements**: `ProfileViewModel.loadAchievements` atualiza `current`/`unlockedAt`, mas não é chamado depois de guardar um `WorkoutLog`. Idealmente, injetar um helper `AchievementEngine` invocado ao terminar um treino.

8. **Bell notification dot**: contador hard-coded a `3`. Sem backend de notificações por enquanto.

9. **SourceKit diagnostics**: durante a edição podem aparecer erros "Cannot find 'X' in scope" e "Type 'Color' has no member 'gymRed'" — são stale (falham enquanto o índice recompila). Depois de um build limpo (⌘⇧K → ⌘B no Xcode) desaparecem.

---

## 6. Próximos passos

### Must-have antes de "v1 shippable"
- [ ] Ligar `StatsView` bar chart ao `StatsViewModel.dailyMinutes` real.
- [ ] Extrair "rotina ativa" para o `HomeView` → `TodaysActivityCard` dinâmico.
- [ ] Implementar fluxo "Start Workout" → criar `WorkoutLog` → disparar `loadAchievements` para unlock.
- [ ] Persistir nome real do exercício (cachear `ExerciseInfo.name` por id) para a `Explore` não mostrar `#123`.

### Nice-to-have
- [ ] Animar transição entre tabs (`matchedGeometryEffect` no pill do nav).
- [ ] Dark mode proper (atualmente o design é já dark-friendly nos ecrãs escuros, mas os ecrãs claros forçam branco).
- [ ] `ExerciseDetailView`: adicionar botão "Add to routine".
- [ ] Swipe-to-delete nas rotinas do Profile.
- [ ] Pull-to-refresh em Home/Explore.

### Testes
- [ ] Unit tests nos ViewModels (mockar `WgerAPIClient` via protocolo).
- [ ] Snapshot tests nas 5 Views principais.
- [ ] Preview providers com `inMemory: true` já incluídos em todas as `#Preview` blocks.

---

## 7. Ordem recomendada para retomar o trabalho

1. Abrir `App/ContentView.swift` → verificar que as 4 tabs renderizam com o custom nav.
2. Corrida inicial em `HomeView` para confirmar que `WgerAPIClient` ainda responde (API pública, sem auth).
3. Em caso de erros SourceKit: ⌘⇧K + ⌘B no Xcode para rebuild do índice.
4. Verificar specs pixel contra `CLAUDE.md §7` e §8.
5. Implementar a lógica de rotina ativa para desbloquear a HomeView "real".

---

*Session: 2026-04-14 → 2026-04-15 · Autor: Rodrigo Rodrigues (com Claude)*
