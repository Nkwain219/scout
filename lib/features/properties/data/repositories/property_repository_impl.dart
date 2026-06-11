import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/property.dart';
import '../../domain/repositories/property_repository.dart';

/// Mock property repository — Cameroon-centric data
/// ~60% Bamenda (North West), rest in Douala, Yaoundé, Buea, Limbe
class MockPropertyRepository implements PropertyRepository {
  static final List<PropertyEntity> mockProperties = _generateMockProperties(); // Made public

  static List<PropertyEntity> _generateMockProperties() {
    return [
      // ── BAMENDA (prop_001 – prop_010, ~60%) ───────────────────────────────
      PropertyEntity(
        id: 'prop_001',
        agentId: 'agent_001',
        agentName: 'Nkeng Patrick',
        agentAvatar: null,
        agentRating: 4.8,
        title: 'Spacious Family Villa – Mile 4 Nkwen',
        description:
            'A beautifully crafted 5-bedroom villa nestled in the peaceful Mile 4 Nkwen neighbourhood of Bamenda. Features include a large compound, a separate boys\' quarters, a borehole, and stunning views of the surrounding hills. The interior is freshly tiled throughout with modern kitchen fittings. Perfect for a growing family or executive residence. Close to Mile 4 Market and major schools.',
        price: 45000000,
        propertyType: PropertyType.villa,
        listingType: ListingType.sale,
        bedrooms: 5,
        bathrooms: 4,
        sqft: 3800,
        yearBuilt: 2020,
        parkingSpaces: 3,
        address: const PropertyAddress(
          street: 'Mile 4 Nkwen',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9597,
        longitude: 10.1456,
        images: [
          'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
          'https://images.unsplash.com/photo-1637244018403-785e7fa8707a?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
        amenities: [
          'Borehole', 'Boys\' Quarters', 'Compound', 'Security Guard',
          'Tiled Throughout', 'Hill Views', 'Backup Generator', 'Solar Panels',
        ],
        status: PropertyStatus.active,
        views: 843,
        featured: true,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 11:00 AM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),

      PropertyEntity(
        id: 'prop_002',
        agentId: 'agent_002',
        agentName: 'Mbah Grace',
        agentRating: 4.7,
        title: 'Modern 3-Bedroom Apartment – Up Station',
        description:
            'Enjoy elevated Bamenda living in this sleek 3-bedroom apartment atop Up Station. The unit features a spectacular view of Bamenda city from the living room terrace, tiled floors, fitted wardrobes, and a modern bathroom suite. Located minutes from the Government Hostel and easily accessible from Commercial Avenue. Water and electricity infrastructure is reliable in this area.',
        price: 150000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 3,
        bathrooms: 2,
        sqft: 1400,
        yearBuilt: 2021,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Up Station',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9631,
        longitude: 10.1483,
        images: [
          'https://images.unsplash.com/photo-1661332618293-6b6204cd87fc?w=800&fit=crop',
          'https://images.unsplash.com/photo-1661332624889-2bb66123d1f7?w=800&fit=crop',
          'https://images.unsplash.com/photo-1586228046763-cd367fc926bf?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1661332618293-6b6204cd87fc?w=800&fit=crop',
        amenities: [
          'City Views', 'Tiled Floors', 'Fitted Wardrobes',
          'Balcony', 'Reliable Water', 'Parking Space',
        ],
        status: PropertyStatus.active,
        views: 612,
        featured: true,
        availability: const PropertyAvailability(
          days: ['tuesday', 'thursday', 'saturday', 'sunday'],
          timeSlots: ['10:00 AM - 12:00 PM', '3:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),

      PropertyEntity(
        id: 'prop_003',
        agentId: 'agent_001',
        agentName: 'Nkeng Patrick',
        agentRating: 4.8,
        title: 'Executive 4-Bedroom House – Mankon',
        description:
            'This well-constructed 4-bedroom house in the prestigious Mankon neighbourhood offers a perfect blend of traditional design and modern comfort. The property includes a spacious compound, a fully tiled kitchen with fitted cabinets, and a master suite with an en-suite bathroom. Mankon is a calm, secure area close to the Mankon Palace and access roads to the ring road. Great investment opportunity.',
        price: 38000000,
        propertyType: PropertyType.house,
        listingType: ListingType.sale,
        bedrooms: 4,
        bathrooms: 3,
        sqft: 2800,
        yearBuilt: 2019,
        parkingSpaces: 2,
        address: const PropertyAddress(
          street: 'Mankon',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9520,
        longitude: 10.1350,
        images: [
          'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
          'https://images.unsplash.com/photo-1661332624889-2bb66123d1f7?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
        amenities: [
          'Compound', 'Fitted Kitchen', 'En-suite Master', 'Borehole',
          'Boys\' Quarters', 'Gated', 'Garden',
        ],
        status: PropertyStatus.active,
        views: 487,
        featured: true,
        availability: const PropertyAvailability(
          days: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
          timeSlots: ['9:00 AM - 11:00 AM', '1:00 PM - 3:00 PM', '4:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),

      PropertyEntity(
        id: 'prop_004',
        agentId: 'agent_003',
        agentName: 'Fon Ernest',
        agentRating: 4.9,
        title: 'Self-Contained Studio – Old Town',
        description:
            'Ideal for a student or young professional, this fully self-contained studio in Bamenda Old Town is clean, modern, and affordable. It features a private bathroom and toilet, tiled floors, a small kitchenette, and a locking gate compound. Regular water supply and occasional power supply. Close to the Commercial Avenue, banks, and transport hubs.',
        price: 35000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 1,
        bathrooms: 1,
        sqft: 420,
        yearBuilt: 2018,
        parkingSpaces: 0,
        address: const PropertyAddress(
          street: 'Old Town',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9541,
        longitude: 10.1455,
        images: [
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
          'https://images.unsplash.com/photo-1761342612067-6d67e26f8203?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
        amenities: [
          'Self-Contained', 'Private Bathroom', 'Kitchenette',
          'Tiled Floors', 'Gated Compound', 'Close to Market',
        ],
        status: PropertyStatus.active,
        views: 312,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 12:00 PM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),

      PropertyEntity(
        id: 'prop_005',
        agentId: 'agent_002',
        agentName: 'Mbah Grace',
        agentRating: 4.7,
        title: '6-Bedroom Storey Building – Nkwen Junction',
        description:
            'A rare commercial and residential investment in Nkwen Junction, Bamenda. This 6-bedroom storey building sits on a large plot along the main road, with ground-floor space suitable for a shop or office. Upper floors feature 3 spacious rooms each with separate kitchen and bathroom. High visibility location with daily foot traffic. Solar system installed.',
        price: 70000000,
        propertyType: PropertyType.house,
        listingType: ListingType.sale,
        bedrooms: 6,
        bathrooms: 5,
        sqft: 5200,
        yearBuilt: 2017,
        parkingSpaces: 4,
        address: const PropertyAddress(
          street: 'Nkwen Junction',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9610,
        longitude: 10.1487,
        images: [
          'https://images.unsplash.com/photo-1695408689798-840a605dea32?w=800&fit=crop',
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
          'https://images.unsplash.com/photo-1661332624889-2bb66123d1f7?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1695408689798-840a605dea32?w=800&fit=crop',
        amenities: [
          'Shop Space', 'Solar System', 'Large Compound', 'Borehole',
          'Main Road Access', 'Security Gate', 'Multiple Units',
        ],
        status: PropertyStatus.active,
        views: 528,
        featured: true,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 12:00 PM', '3:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
      ),

      PropertyEntity(
        id: 'prop_006',
        agentId: 'agent_003',
        agentName: 'Fon Ernest',
        agentRating: 4.9,
        title: '2-Bedroom Flat – Bayelle Neighbourhood',
        description:
            'A quiet and serene 2-bedroom flat in the Bayelle neighbourhood of Bamenda. The open-plan living and dining area leads to a furnished kitchen with gas cooker included. Tiled throughout, with a private water tank and regular ENEO power supply. Ideal for a small family or couple. The landlord lives on the compound and maintains a friendly, secure environment.',
        price: 90000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 2,
        bathrooms: 1,
        sqft: 980,
        yearBuilt: 2020,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Bayelle',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9558,
        longitude: 10.1469,
        images: [
          'https://images.unsplash.com/photo-1670159269165-0482a6fc38b9?w=800&fit=crop',
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1670159269165-0482a6fc38b9?w=800&fit=crop',
        amenities: [
          'Furnished Kitchen', 'Gas Cooker', 'Water Tank',
          'Regular Power', 'Tiled', 'Quiet Compound',
        ],
        status: PropertyStatus.active,
        views: 274,
        featured: false,
        availability: const PropertyAvailability(
          days: ['tuesday', 'thursday', 'saturday', 'sunday'],
          timeSlots: ['10:00 AM - 1:00 PM', '3:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 18)),
      ),

      PropertyEntity(
        id: 'prop_007',
        agentId: 'agent_001',
        agentName: 'Nkeng Patrick',
        agentRating: 4.8,
        title: 'Hill-View Bungalow – Mulang',
        description:
            'Perched on a gentle hill in Mulang, Bamenda, this solid 3-bedroom bungalow offers breathtaking panoramic views of the city and surrounding Bamenda hills. Built with cement bricks and iron roof, the property has a large yard suitable for gardening or children\'s play. Borehole water supply, wood-burning kitchen, and external toilet/shower currently being upgraded.',
        price: 18000000,
        propertyType: PropertyType.house,
        listingType: ListingType.sale,
        bedrooms: 3,
        bathrooms: 2,
        sqft: 1600,
        yearBuilt: 2015,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Mulang',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9489,
        longitude: 10.1412,
        images: [
          'https://images.unsplash.com/photo-1637244018403-785e7fa8707a?w=800&fit=crop',
          'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1637244018403-785e7fa8707a?w=800&fit=crop',
        amenities: [
          'Hill Views', 'Large Yard', 'Borehole', 'Garden Space',
          'Solid Construction', 'Quiet Environment',
        ],
        status: PropertyStatus.active,
        views: 195,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'saturday'],
          timeSlots: ['9:00 AM - 12:00 PM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 18)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),

      PropertyEntity(
        id: 'prop_008',
        agentId: 'agent_002',
        agentName: 'Mbah Grace',
        agentRating: 4.7,
        title: 'Commercial Plaza – Hospital Roundabout',
        description:
            'A prime commercial property strategically located near Hospital Roundabout, Bamenda — one of the city\'s busiest intersections. The ground floor has 4 lockable shops, and the first floor offers 2 large offices currently rented. The property generates consistent rental income. Road frontage of approximately 30 metres ensures maximum visibility.',
        price: 95000000,
        propertyType: PropertyType.commercial,
        listingType: ListingType.sale,
        bedrooms: 0,
        bathrooms: 4,
        sqft: 6000,
        yearBuilt: 2014,
        parkingSpaces: 6,
        address: const PropertyAddress(
          street: 'Hospital Roundabout',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9600,
        longitude: 10.1500,
        images: [
          'https://images.unsplash.com/photo-1691147421207-d4274cfb482d?w=800&fit=crop',
          'https://images.unsplash.com/photo-1586228046763-cd367fc926bf?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1691147421207-d4274cfb482d?w=800&fit=crop',
        amenities: [
          '4 Ground-Floor Shops', '2 Office Units', 'Road Frontage',
          'High-Traffic Location', 'Rental Income', 'Security',
        ],
        status: PropertyStatus.active,
        views: 731,
        featured: true,
        availability: const PropertyAvailability(
          days: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
          timeSlots: ['9:00 AM - 12:00 PM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),

      PropertyEntity(
        id: 'prop_009',
        agentId: 'agent_003',
        agentName: 'Fon Ernest',
        agentRating: 4.9,
        title: 'New 3-Bed Apartment – Nkambe Road, Mile 2',
        description:
            'Brand new 3-bedroom apartment on Nkambe Road, Mile 2, Bamenda. This is the first occupancy — never been lived in. Features include Italian floor tiles, plaster-and-paint finish throughout, a fitted kitchen with overhead cabinets, and a modern bathroom with shower. The building has 24/7 security, a backup generator connection point, and a shared borehole.',
        price: 130000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 3,
        bathrooms: 2,
        sqft: 1350,
        yearBuilt: 2023,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Nkambe Road, Mile 2',
          city: 'Bamenda',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9575,
        longitude: 10.1440,
        images: [
          'https://images.unsplash.com/photo-1645264531554-ea687bf4591e?w=800&fit=crop',
          'https://images.unsplash.com/photo-1670159269165-0482a6fc38b9?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1645264531554-ea687bf4591e?w=800&fit=crop',
        amenities: [
          'Brand New', 'Italian Tiles', 'Fitted Kitchen',
          'Generator Connection', 'Borehole', 'Security', 'First Occupancy',
        ],
        status: PropertyStatus.active,
        views: 418,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
          timeSlots: ['8:00 AM - 11:00 AM', '1:00 PM - 4:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 8)),
      ),

      PropertyEntity(
        id: 'prop_010',
        agentId: 'agent_001',
        agentName: 'Nkeng Patrick',
        agentRating: 4.8,
        title: 'Investment Land – Bambili, Bambili Road',
        description:
            'A 1000 m² titled plot of land in fast-developing Bambili, just outside Bamenda, along the Bambili Road. The land is flat, fenced on two sides, with a clear title deed ready for transfer. Ideal for building a residential estate, school, or commercial project. The University of Bamenda is only 3 km away, ensuring long-term demand. Price is negotiable for serious buyers.',
        price: 12000000,
        propertyType: PropertyType.land,
        listingType: ListingType.sale,
        bedrooms: 0,
        bathrooms: 0,
        sqft: 10764,
        yearBuilt: 0,
        parkingSpaces: 0,
        address: const PropertyAddress(
          street: 'Bambili Road',
          city: 'Bambili',
          state: 'North West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 5.9792,
        longitude: 10.2350,
        images: [
          'https://images.unsplash.com/photo-1659947234279-92bc8f2cd2fe?w=800&fit=crop',
          'https://images.unsplash.com/photo-1637244018403-785e7fa8707a?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1659947234279-92bc8f2cd2fe?w=800&fit=crop',
        amenities: [
          'Title Deed', 'Flat Land', 'Fenced (2 sides)', 'Good Road Access',
          'Near University', 'Negotiable', '1000 m²',
        ],
        status: PropertyStatus.active,
        views: 223,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 1:00 PM', '3:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),

      // ── DOUALA (prop_011 – prop_013) ──────────────────────────────────────
      PropertyEntity(
        id: 'prop_011',
        agentId: 'agent_004',
        agentName: 'Chantal Ngono',
        agentRating: 4.8,
        title: 'Luxury Penthouse – Bonanjo, Douala',
        description:
            'An exceptional penthouse on the top floor of a premium building in the prestigious Bonanjo district of Douala — the economic capital of Cameroon. The 4-bedroom unit spans 300 m² and features floor-to-ceiling windows with port views, a private rooftop terrace, a gourmet kitchen, and a home office. Building includes backup generator, treated water, 24/7 security, and a private lift.',
        price: 120000000,
        propertyType: PropertyType.condo,
        listingType: ListingType.sale,
        bedrooms: 4,
        bathrooms: 3,
        sqft: 3200,
        yearBuilt: 2022,
        parkingSpaces: 2,
        address: const PropertyAddress(
          street: 'Rue Joffre, Bonanjo',
          city: 'Douala',
          state: 'Littoral Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 4.0511,
        longitude: 9.7085,
        images: [
          'https://images.unsplash.com/photo-1661332618293-6b6204cd87fc?w=800&fit=crop',
          'https://images.unsplash.com/photo-1661332624889-2bb66123d1f7?w=800&fit=crop',
          'https://images.unsplash.com/photo-1586228046763-cd367fc926bf?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1661332618293-6b6204cd87fc?w=800&fit=crop',
        amenities: [
          'Rooftop Terrace', 'Port Views', 'Home Office', 'Private Lift',
          'Backup Generator', 'Concierge', '24/7 Security', 'Treated Water',
        ],
        status: PropertyStatus.active,
        views: 1543,
        featured: true,
        availability: const PropertyAvailability(
          days: ['tuesday', 'thursday', 'saturday'],
          timeSlots: ['10:00 AM - 12:00 PM', '3:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),

      PropertyEntity(
        id: 'prop_012',
        agentId: 'agent_004',
        agentName: 'Chantal Ngono',
        agentRating: 4.8,
        title: 'Modern 3-Bed Apartment – Akwa, Douala',
        description:
            'Smartly located in the vibrant Akwa district, this 3-bedroom apartment is ideal for expats and professionals. The building has an intercom system, backup generator, treated water, and private parking. Tiled throughout with air conditioning in the master bedroom and living room. Close to the city\'s best restaurants, banks, and the Douala International Airport.',
        price: 350000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 3,
        bathrooms: 2,
        sqft: 1600,
        yearBuilt: 2020,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Rue de la Joie, Akwa',
          city: 'Douala',
          state: 'Littoral Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 4.0530,
        longitude: 9.7060,
        images: [
          'https://images.unsplash.com/photo-1661332618293-6b6204cd87fc?w=800&fit=crop',
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1661332618293-6b6204cd87fc?w=800&fit=crop',
        amenities: [
          'Air Conditioning', 'Backup Generator', 'Treated Water',
          'Intercom', 'Parking', 'Close to Airport',
        ],
        status: PropertyStatus.active,
        views: 728,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 11:00 AM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 9)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),

      PropertyEntity(
        id: 'prop_013',
        agentId: 'agent_004',
        agentName: 'Chantal Ngono',
        agentRating: 4.8,
        title: '5-Bedroom Villa with Pool – Bastos Quarter, Douala',
        description:
            'Discover the pinnacle of Douala luxury in this magnificent 5-bedroom villa located in the exclusive Bastos-style quarter of Bonabéri. This property features a private swimming pool, a landscaped garden, a double garage, staff quarters, and a state-of-the-art security system. The interior is designer-finished with imported tiles, drop-down ceilings, and custom cabinetry throughout.',
        price: 250000000,
        propertyType: PropertyType.villa,
        listingType: ListingType.sale,
        bedrooms: 5,
        bathrooms: 5,
        sqft: 5800,
        yearBuilt: 2021,
        parkingSpaces: 4,
        address: const PropertyAddress(
          street: 'Bonabéri Estate',
          city: 'Douala',
          state: 'Littoral Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 4.0730,
        longitude: 9.6810,
        images: [
          'https://images.unsplash.com/photo-1670159269165-0482a6fc38b9?w=800&fit=crop',
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1670159269165-0482a6fc38b9?w=800&fit=crop',
        amenities: [
          'Swimming Pool', 'Landscaped Garden', 'Staff Quarters',
          'Smart Security', 'Double Garage', 'Designer Interior', 'Borehole',
        ],
        status: PropertyStatus.active,
        views: 2104,
        featured: true,
        availability: const PropertyAvailability(
          days: ['tuesday', 'friday', 'saturday'],
          timeSlots: ['10:00 AM - 1:00 PM', '3:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),

      // ── YAOUNDÉ (prop_014 – prop_015) ─────────────────────────────────────
      PropertyEntity(
        id: 'prop_014',
        agentId: 'agent_005',
        agentName: 'Takam Joseph',
        agentRating: 4.6,
        title: 'Elegant 4-Bed House – Bastos, Yaoundé',
        description:
            'A distinguished 4-bedroom residence in the diplomatic Bastos quarter of Yaoundé — ideal for diplomats, senior civil servants, or executives. The property features a private garden, a covered terrace, a double garage, and a staff studio. High-quality tile work throughout, fitted kitchen, and individual solar water heater. Situated mere minutes from embassies, supermarkets, and international schools.',
        price: 80000000,
        propertyType: PropertyType.house,
        listingType: ListingType.sale,
        bedrooms: 4,
        bathrooms: 3,
        sqft: 3500,
        yearBuilt: 2018,
        parkingSpaces: 2,
        address: const PropertyAddress(
          street: 'Bastos Quarter',
          city: 'Yaoundé',
          state: 'Centre Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 3.8667,
        longitude: 11.5174,
        images: [
          'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
          'https://images.unsplash.com/photo-1586228046763-cd367fc926bf?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1615463669098-521a22047a1e?w=800&fit=crop',
        amenities: [
          'Private Garden', 'Covered Terrace', 'Double Garage',
          'Staff Studio', 'Solar Water Heater', 'Near Embassies',
        ],
        status: PropertyStatus.active,
        views: 934,
        featured: true,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'friday'],
          timeSlots: ['9:00 AM - 11:00 AM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 11)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
      ),

      PropertyEntity(
        id: 'prop_015',
        agentId: 'agent_005',
        agentName: 'Takam Joseph',
        agentRating: 4.6,
        title: '2-Bedroom Apartment – Omnisport, Yaoundé',
        description:
            'A modern 2-bedroom apartment in the lively Omnisport neighbourhood of Yaoundé, close to the Ahmadou Ahidjo Stadium and main commercial hubs. The apartment is fully tiled, with a fitted kitchen, regular water supply, and ENEO power connection. The building has a backup generator and a shared compound. Perfect for a couple or small family wanting city accessibility.',
        price: 110000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 2,
        bathrooms: 1,
        sqft: 900,
        yearBuilt: 2019,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Omnisport Avenue',
          city: 'Yaoundé',
          state: 'Centre Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 3.8480,
        longitude: 11.5020,
        images: [
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
          'https://images.unsplash.com/photo-1761342612067-6d67e26f8203?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
        amenities: [
          'Fitted Kitchen', 'Regular Water', 'Generator Backup',
          'Tiled', 'Parking', 'Central Location',
        ],
        status: PropertyStatus.active,
        views: 365,
        featured: false,
        availability: const PropertyAvailability(
          days: ['tuesday', 'thursday', 'saturday', 'sunday'],
          timeSlots: ['9:00 AM - 12:00 PM', '3:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 24)),
      ),

      // ── BUEA & LIMBE (prop_016 – prop_017) ────────────────────────────────
      PropertyEntity(
        id: 'prop_016',
        agentId: 'agent_006',
        agentName: 'Arrey Sandra',
        agentRating: 4.7,
        title: 'Cool-Climate House – Great Soppo, Buea',
        description:
            'Experience the cool mountain climate of Buea in this solid 3-bedroom house in Great Soppo, with a beautiful view of Mount Cameroon. Built with quality materials, the house features a large sitting room, tiled floors, a compound with a small garden, and reliable water supply from a private tank. Buea\'s University of Buea is just 10 minutes away, making this great for academics or investors.',
        price: 22000000,
        propertyType: PropertyType.house,
        listingType: ListingType.sale,
        bedrooms: 3,
        bathrooms: 2,
        sqft: 1800,
        yearBuilt: 2017,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Great Soppo',
          city: 'Buea',
          state: 'South West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 4.1597,
        longitude: 9.2417,
        images: [
          'https://images.unsplash.com/photo-1637244018403-785e7fa8707a?w=800&fit=crop',
          'https://images.unsplash.com/photo-1586228046763-cd367fc926bf?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1637244018403-785e7fa8707a?w=800&fit=crop',
        amenities: [
          'Mountain Views', 'Cool Climate', 'Private Water Tank',
          'Garden', 'Near University', 'Tiled Floors',
        ],
        status: PropertyStatus.active,
        views: 312,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'wednesday', 'saturday'],
          timeSlots: ['9:00 AM - 12:00 PM', '2:00 PM - 5:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 16)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),

      PropertyEntity(
        id: 'prop_017',
        agentId: 'agent_006',
        agentName: 'Arrey Sandra',
        agentRating: 4.7,
        title: 'Beachside Apartment – Mabeta, Limbe',
        description:
            'Wake up to the sound of Atlantic Ocean waves in this seaside 2-bedroom apartment in Mabeta New Layout, Limbe. Walking distance to the famous Limbe Wildlife Centre and Limbe beaches. The apartment is furnished, with ceiling fans in every room, a balcony overlooking the sea, and parking for one vehicle. Monthly rent is all-inclusive of water. Available from March 2025.',
        price: 100000,
        propertyType: PropertyType.apartment,
        listingType: ListingType.rent,
        bedrooms: 2,
        bathrooms: 1,
        sqft: 1050,
        yearBuilt: 2016,
        parkingSpaces: 1,
        address: const PropertyAddress(
          street: 'Mabeta New Layout',
          city: 'Limbe',
          state: 'South West Region',
          zipCode: '',
          country: 'Cameroon',
        ),
        latitude: 4.0197,
        longitude: 9.2058,
        images: [
          'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
          'https://images.unsplash.com/photo-1670159269165-0482a6fc38b9?w=800&fit=crop',
        ],
        primaryImage: 'https://images.unsplash.com/photo-1696541665406-a2517f84f934?w=800&fit=crop',
        amenities: [
          'Sea Views', 'Beachside', 'Furnished', 'Balcony',
          'Water Inclusive', 'Near Wildlife Centre', 'Parking',
        ],
        status: PropertyStatus.active,
        views: 289,
        featured: false,
        availability: const PropertyAvailability(
          days: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
          timeSlots: ['9:00 AM - 1:00 PM', '3:00 PM - 6:00 PM'],
          blockedDates: [],
        ),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getProperties({
    PropertyFilter? filter,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    var properties = List<PropertyEntity>.from(mockProperties);

    if (filter != null) {
      if (filter.listingType != null) {
        properties = properties.where((p) => p.listingType == filter.listingType).toList();
      }
      if (filter.minPrice != null) {
        properties = properties.where((p) => p.price >= filter.minPrice!).toList();
      }
      if (filter.maxPrice != null) {
        properties = properties.where((p) => p.price <= filter.maxPrice!).toList();
      }
      if (filter.minBedrooms != null) {
        properties = properties.where((p) => p.bedrooms >= filter.minBedrooms!).toList();
      }
      if (filter.types != null && filter.types!.isNotEmpty) {
        properties = properties.where((p) => filter.types!.contains(p.propertyType)).toList();
      }
      if (filter.city != null && filter.city!.isNotEmpty) {
        final city = filter.city!.toLowerCase();
        properties = properties
            .where((p) => p.address.city.toLowerCase().contains(city))
            .toList();
      }
    }

    if (sortBy == 'price_asc') {
      properties.sort((a, b) => a.price.compareTo(b.price));
    } else if (sortBy == 'price_desc') {
      properties.sort((a, b) => b.price.compareTo(a.price));
    } else {
      properties.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final start = (page - 1) * pageSize;
    if (start >= properties.length) return const Right([]);
    final end = (start + pageSize).clamp(0, properties.length);
    return Right(properties.sublist(start, end));
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getFeaturedProperties() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final featured = mockProperties.where((p) => p.featured).toList();
    return Right(featured);
  }

  @override
  Future<Either<Failure, PropertyEntity>> getPropertyById(String id) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final property = mockProperties.where((p) => p.id == id).firstOrNull;
    if (property == null) {
      return const Left(NotFoundFailure(message: 'Property not found'));
    }
    return Right(property);
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> searchProperties(String query) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final q = query.toLowerCase();
    final results = mockProperties.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.address.city.toLowerCase().contains(q) ||
          p.address.state.toLowerCase().contains(q) ||
          p.address.street.toLowerCase().contains(q) ||
          p.propertyTypeLabel.toLowerCase().contains(q);
    }).toList();
    return Right(results);
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getPropertiesByAgent(String agentId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final results = mockProperties.where((p) => p.agentId == agentId).toList();
    return Right(results);
  }

  @override
  Future<Either<Failure, String>> addProperty(PropertyEntity property) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    mockProperties.add(property);
    return Right(property.id);
  }

  @override
  Future<Either<Failure, void>> updateProperty(PropertyEntity property) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final index = mockProperties.indexWhere((p) => p.id == property.id);
    if (index != -1) mockProperties[index] = property;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deleteProperty(String id) async {
    await Future.delayed(const Duration(milliseconds: 800));
    mockProperties.removeWhere((p) => p.id == id);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> incrementViews(String id) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<PropertyEntity>>> getSimilarProperties(
    String propertyId,
    PropertyType type,
  ) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final similar = mockProperties
        .where((p) => p.id != propertyId && p.propertyType == type)
        .take(5)
        .toList();
    return Right(similar);
  }
}

extension _ListFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
