# multiple inheritance - one class can have more that 1 parent 


class P1:
    def p_1_fun(self):
        print ("inside parent 1")

    def test(self):
        print("P1")


class P2:
    def p_2_fun(self):
        print ("inside parent 2")
    
    def test(self):
        print("P2")

class Child(P1,P2):
    def child_func(self):
        print ("inside child")

    def test_p2(self):   # cannot use p2 test with this
        P2.test(self)


c = Child()

c.p_1_fun()
c.p_2_fun()
c.child_func()

c.test() #whta ever is first will be priority

