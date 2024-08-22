package hongtools.test

import std.unittest.testmacro.*
import std.sync.*
import std.time.*
import std.collection.*
import hongtools.macros.*

private var flag = false
private var mutex = ReentrantMutex()
private func produce() {
    synchronized (mutex) {
        if (flag) {
            throw Exception("Factory function was called twice.")
        }
        sleep(Duration.millisecond * 100)
        flag = true
        6
    }
}

class MyLazyClass {

    @Lazy[factory = { => 1}, threadSafe = false] public var a: Int
    @Lazy[factory = { => 2}, threadSafe = false] public var b: Int
    @Lazy[factory = { => 
        3
    }, threadSafe = false] public var c: Int
    @Lazy[factory = { => 4}] protected let d: Int
    @Lazy[factory = { => 5}] public static let e: Int
    @Lazy[factory = produce] public var f: Int
    @Lazy[factory = { => produce()},
        threadSafe = false] public var g: Int

}

@Test
class TestLazy {
    @TestCase
    func lazy_computeValue() {
        @Assert(MyLazyClass().a, 1)
        @Assert(MyLazyClass().b, 2)
        @Assert(MyLazyClass().c, 3)
        @Assert(MyLazyClass().d, 4)
        @Assert(MyLazyClass.e, 5)
        @Assert(MyLazyClass().f, 6)
    }

    @TestCase
    func lazy_concorruentGet_safe() {
        let c = MyLazyClass()
        for (_ in 0..1000) {
            spawn {
                @Assert(c.f, 6)
            }
        }
    }

    @TestCase
    func lazy_concorruentGet_unsafe() {
        let c = MyLazyClass()
        let flag = AtomicBool(false)
        0..1000 |> map { _ =>
            spawn {
                try {
                    @Assert(c.g, 6)
                } catch (_) {
                    flag.store(true)
                }
            }
        } |> forEach { f =>
            f.get()
        }
        @Assert(flag.load())
    }
}