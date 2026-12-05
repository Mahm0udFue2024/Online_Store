package com.onlinestore.controller;

import com.onlinestore.dao.CartDAO;
import com.onlinestore.dao.ProductDAO;
import com.onlinestore.dao.InventoryDAO;

import com.onlinestore.model.Cart;
import com.onlinestore.model.CartItem;
import com.onlinestore.model.Product;
import com.onlinestore.model.Inventory;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.math.BigDecimal;
import java.util.List;

import static org.mockito.Mockito.*;

public class CartControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;
    private RequestDispatcher dispatcher;

    // ==========================================
    // SETUP
    // ==========================================

    @BeforeEach
    void setUp() {

        request = mock(HttpServletRequest.class);

        response = mock(HttpServletResponse.class);

        session = mock(HttpSession.class);

        dispatcher = mock(RequestDispatcher.class);
    }

    // ==========================================
    // TEST 1: CART WITHOUT LOGIN
    // ==========================================

    @Test
    void testCartWithoutLogin() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        when(request.getSession(false))
                .thenReturn(null);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/login"
        );
    }

    // ==========================================
    // TEST 2: INVALID SESSION
    // ==========================================

    @Test
    void testCartWithInvalidSession() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(null);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/login"
        );
    }

    // ==========================================
    // TEST 3: INVALID USER OBJECT
    // ==========================================

    @Test
    void testCartWithInvalidUser() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn("Mahmoud");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/login"
        );
    }

    // ==========================================
    // TEST 4: ADMIN CANNOT ACCESS CART
    // ==========================================

    @Test
    void testAdminCannotAccessCart() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Only customers can access shopping carts."
        );
    }

    // ==========================================
    // TEST 5: INVALID CART ACTION
    // ==========================================

    @Test
    void testInvalidCartAction() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("deleteAllOrders");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/cart"
                + "?error=Invalid+cart+action."
        );
    }

    // ==========================================
    // TEST 6: INVALID PRODUCT ID
    // ==========================================

    @Test
    void testAddProductWithInvalidId() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("-5");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/cart"
                + "?error=Invalid+Product+ID."
        );
    }

    // ==========================================
    // TEST 7: INVALID QUANTITY
    // ==========================================

    @Test
    void testAddProductWithInvalidQuantity() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("-3");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/cart"
                + "?error=Invalid+Quantity."
        );
    }

    // ==========================================
    // TEST 8: PRODUCT DOES NOT EXIST
    // ==========================================

    @Test
    void testAddUnavailableProduct() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("2");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(15))
                                         .thenReturn(null);
                             }
                     )) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?error=Product+is+unavailable."
            );
        }
    }

    // ==========================================
    // TEST 9: PRODUCT IS INACTIVE
    // ==========================================

    @Test
    void testAddInactiveProduct() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Product product = mock(Product.class);

        when(product.isActive())
                .thenReturn(false);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("2");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<ProductDAO> mockedProducts =
                     mockConstruction(
                             ProductDAO.class,
                             (mock, context) -> {

                                 when(mock.findById(15))
                                         .thenReturn(product);
                             }
                     )) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?error=Product+is+unavailable."
            );
        }
    }

    // ==========================================
    // TEST 10: PRODUCT HAS NO INVENTORY
    // ==========================================

    @Test
    void testAddProductWithoutInventory() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Product product = mock(Product.class);

        when(product.isActive())
                .thenReturn(true);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("2");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findById(15))
                                        .thenReturn(product);
                            }
                    );

            MockedConstruction<CartDAO> mockedCarts =
                    mockConstruction(
                            CartDAO.class,
                            (mock, context) -> {

                                when(mock.getOrCreateCart(10))
                                        .thenReturn(cart);
                            }
                    );

            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findByProductId(15))
                                        .thenReturn(null);
                            }
                    )
        ) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?error=Requested+quantity+exceeds+available+stock."
            );

            verify(
                    mockedCarts.constructed().get(0),
                    never()
            ).addItem(anyInt(), anyInt(), anyInt());
        }
    }

    // ==========================================
    // TEST 11: INSUFFICIENT STOCK
    // ==========================================

    @Test
    void testAddProductWithInsufficientStock() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Product product = mock(Product.class);

        when(product.isActive())
                .thenReturn(true);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        Inventory inventory = new Inventory();

        inventory.setProductId(15);
        inventory.setQuantity(2);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("5");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findById(15))
                                        .thenReturn(product);
                            }
                    );

            MockedConstruction<CartDAO> mockedCarts =
                    mockConstruction(
                            CartDAO.class,
                            (mock, context) -> {

                                when(mock.getOrCreateCart(10))
                                        .thenReturn(cart);
                            }
                    );

            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findByProductId(15))
                                        .thenReturn(inventory);
                            }
                    )
        ) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?error=Requested+quantity+exceeds+available+stock."
            );

            verify(
                    mockedCarts.constructed().get(0),
                    never()
            ).addItem(anyInt(), anyInt(), anyInt());
        }
    }

    // ==========================================
    // TEST 12: ADD PRODUCT SUCCESSFULLY
    // ==========================================

    @Test
    void testAddProductSuccessfully() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Product product = mock(Product.class);

        when(product.isActive())
                .thenReturn(true);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        Inventory inventory = new Inventory();

        inventory.setProductId(15);
        inventory.setQuantity(20);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("add");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("2");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findById(15))
                                        .thenReturn(product);
                            }
                    );

            MockedConstruction<CartDAO> mockedCarts =
                    mockConstruction(
                            CartDAO.class,
                            (mock, context) -> {

                                when(mock.getOrCreateCart(10))
                                        .thenReturn(cart);

                                when(mock.addItem(5, 15, 2))
                                        .thenReturn(true);
                            }
                    );

            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findByProductId(15))
                                        .thenReturn(inventory);
                            }
                    )
        ) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedCarts.constructed().get(0)
            ).addItem(5, 15, 2);

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?message=Product+added+to+cart+successfully."
            );
        }
    }

    // ==========================================
    // TEST 13: UPDATE PRODUCT NOT IN CART
    // ==========================================

    @Test
    void testUpdateProductNotInCart() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("update");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("3");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CartDAO> mockedCarts =
                     mockConstruction(
                             CartDAO.class,
                             (mock, context) -> {

                                 when(mock.getOrCreateCart(10))
                                         .thenReturn(cart);
                             }
                     )) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?error=Product+was+not+found+in+your+cart."
            );
        }
    }

    // ==========================================
    // TEST 14: UPDATE CART QUANTITY SUCCESSFULLY
    // ==========================================

    @Test
    void testUpdateCartQuantitySuccessfully() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        CartItem item = new CartItem();

        item.setProductId(15);
        item.setQuantity(2);
        item.setPrice(new BigDecimal("100.00"));

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);
        cart.setItems(List.of(item));

        Product product = mock(Product.class);

        when(product.isActive())
                .thenReturn(true);

        Inventory inventory = new Inventory();

        inventory.setProductId(15);
        inventory.setQuantity(20);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("update");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("5");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (
            MockedConstruction<CartDAO> mockedCarts =
                    mockConstruction(
                            CartDAO.class,
                            (mock, context) -> {

                                when(mock.getOrCreateCart(10))
                                        .thenReturn(cart);

                                when(mock.updateQuantity(5, 15, 5))
                                        .thenReturn(true);
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findById(15))
                                        .thenReturn(product);
                            }
                    );

            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findByProductId(15))
                                        .thenReturn(inventory);
                            }
                    )
        ) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedCarts.constructed().get(0)
            ).updateQuantity(5, 15, 5);

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?message=Cart+quantity+updated+successfully."
            );
        }
    }

    // ==========================================
    // TEST 15: REMOVE PRODUCT SUCCESSFULLY
    // ==========================================

    @Test
    void testRemoveProductSuccessfully() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("remove");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CartDAO> mockedCarts =
                     mockConstruction(
                             CartDAO.class,
                             (mock, context) -> {

                                 when(mock.getOrCreateCart(10))
                                         .thenReturn(cart);

                                 when(mock.removeItem(5, 15))
                                         .thenReturn(true);
                             }
                     )) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedCarts.constructed().get(0)
            ).removeItem(5, 15);

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?message=Product+removed+from+cart+successfully."
            );
        }
    }

    // ==========================================
    // TEST 16: REMOVE PRODUCT NOT IN CART
    // ==========================================

    @Test
    void testRemoveProductNotInCart() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getParameter("action"))
                .thenReturn("remove");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<CartDAO> mockedCarts =
                     mockConstruction(
                             CartDAO.class,
                             (mock, context) -> {

                                 when(mock.getOrCreateCart(10))
                                         .thenReturn(cart);

                                 when(mock.removeItem(5, 15))
                                         .thenReturn(false);
                             }
                     )) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/cart"
                    + "?error=Product+was+not+found+in+your+cart."
            );
        }
    }

    // ==========================================
    // TEST 17: DISPLAY EMPTY CART
    // ==========================================

    @Test
    void testDisplayEmptyCart() throws Exception {

        // Arrange

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        Cart cart = new Cart();

        cart.setId(5);
        cart.setUserId(10);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        when(request.getRequestDispatcher(
                "/views/customer/cart.jsp"
        )).thenReturn(dispatcher);

        try (MockedConstruction<CartDAO> mockedCarts =
                     mockConstruction(
                             CartDAO.class,
                             (mock, context) -> {

                                 when(mock.getOrCreateCart(10))
                                         .thenReturn(cart);
                             }
                     )) {

            CartController controller =
                    new CartController();

            controller.init();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "cartItems",
                    List.of()
            );

            verify(request).setAttribute(
                    "cartTotal",
                    BigDecimal.ZERO
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }

    // ==========================================
    // TEST 18: POST WITHOUT LOGIN
    // ==========================================

    @Test
    void testPostWithoutLogin() throws Exception {

        // Arrange

        CartController controller =
                new CartController();

        when(request.getSession(false))
                .thenReturn(null);

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        when(request.getParameter("action"))
                .thenReturn("add");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/login"
        );
    }

}