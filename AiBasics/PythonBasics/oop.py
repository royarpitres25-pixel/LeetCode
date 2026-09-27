# In OOP - we have classes and objects

class Biryani:
    # protienType: chicken #string
    # noOfPlate: 1 #int
    # spicy: false #boolean

    #Note: Whatever we write inside the class is called a member of the class

    def __init__(self, protien_type, no_of_plate, is_spicy=True)  :   # this is the constructor cannot have more than 1 custructor

        self.protien_type = protien_type
        self.no_of_plate = no_of_plate
        self.is_spicy = is_spicy


my_biryani = Biryani ("Chicken",1,True)         #created an object as new in C#
print(my_biryani.is_spicy)
print(my_biryani.protien_type)
