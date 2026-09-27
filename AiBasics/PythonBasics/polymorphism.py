class Test:
    # def add (self, a,b):
    #     return a+b
    def add (self, a,b,c=None):      #function overloading
        if c is None:
            return a+b
        return a+b+c
    
obj = Test()
print(obj.add(1,2))
print(obj.add(1,2,3))

