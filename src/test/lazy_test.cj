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

    @Lazy[{ => 1}, false] public var a: Int
    @Lazy[{ => 2}, false] public var b: Int
    @Lazy[{ => 
        3
    }, false] public var c: Int
    @Lazy[{ => 4}] protected let d: Int
    @Lazy[{ => 5}] public static let e: Int
    @Lazy[{ => produce()}] public var f: Int
    @Lazy[{ => produce()}, false] public var g: Int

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
        for (i in 0..1000) {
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