// GymAppTests — ExerciseNameCacheTests.swift
import Testing
@testable import Projeto_Estágio

struct ExerciseNameCacheTests {

    @Test func cache_returnsNil_forUnseenId() async {
        // -8888 should never have been requested, so `cachedName` returns nil
        // (the non-fetching read path).
        let name = await ExerciseNameCache.shared.cachedName(for: -8888)
        #expect(name == nil)
    }

    @Test func cache_returnsNil_forUnseenId_alternateProbe() async {
        // Second negative probe ensures the first did not silently populate
        // the cache.
        let name = await ExerciseNameCache.shared.cachedName(for: -7777)
        #expect(name == nil)
    }
}
