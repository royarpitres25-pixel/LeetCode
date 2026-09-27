from typing import override

class Parent:
    def __init__(self, name):
        self.name = name
        

    @staticmethod
    def my_static_function_parent():
        print("static function Parent")

    def test_function(self):
        print("inside paraent class")

    def test_function2(self):
        print("inside paraent class fun 2")

class Child(Parent):
    def __init__(self, name):
        self.name = name 

    @staticmethod
    def my_static_function():
        print("static function")

    def my_function(self):          # non ststic function - have to write self
        print("Inside child class")
    @override #good practice to write , does matter if we dont
    def test_function(self):            # function overriding 
        super().test_function()             # using super to access parants non static function
        print("inside child copy function class")

class Child2(Child):
    def __init__(self, name, age):
        #self.name = name        # instead of again adding name
        super().__init__(name)    # we can use parents cunstructor's name property
        self.age = age      # it works but super should be first the other properties

p = Parent("Adarsh")       
c = Child("Amisha")

p.test_function()
c.my_function()
c.test_function2()
c.test_function()
c.my_static_function()

p.my_static_function_parent()
Parent.my_static_function_parent()
c.my_static_function_parent()
Child.my_static_function_parent()
#p.my_function()            #this will give error


# in python. when we are inside a class and we want to refer to a 
# non-static member of the same class, we use 'self'.

# in python. when we are inside a class and we want to refer to a 
# non-static member of the PARENT class, we use 'super'.

c.test_function()

c2 = Child2("Arpit", 30)
print(c2.name)
