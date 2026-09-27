
class Animal:
    type = "Dog"            # class variable it is static
    def __init__(self, name):
        self.name = name

animal = Animal("Niko")
print(animal.type)
print(Animal.type)

Animal.type = "cat"
print(Animal.type, animal.type)     # animal.type is nnot created there fore pointing to class varialbel 

animal.type = "mouse"
print(Animal.type, animal.type)

animal.color = "brown"          #created a new object which was not existing before 
print(animal.color)         

Animal.color = "green"          
print(Animal.color, animal.color) 